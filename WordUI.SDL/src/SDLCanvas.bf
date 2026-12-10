using System;
using System.Collections;

using SDL3;
using SDL3_ttf;

namespace WordUI;

// Concrete drawing surface over SDL_Renderer + SDL3_ttf.
struct SdlCanvasState
{
	public Point2 Offset;
	public float Scale;
}

public class SDLCanvas : ICanvas
{
	SDL_Renderer* mRenderer;
	TTF_Font* mFont;

	// SDL keeps only one clip rect; we maintain the stack and intersection so
	// nested clip regions (a scroll view inside another) compose correctly.
	List<SDL_Rect> mClipStack = new .() ~ delete _;

	// SDL3's renderer supports a uniform scale but not arbitrary rotation, so the
	// canvas tracks offset + uniform scale in software. Rotation is a no-op here.
	List<SdlCanvasState> mStateStack = new .() ~ delete _;
	Point2 mOffset = .(0, 0);
	float mScale = 1;

	float mDpiScale = 1;
	Dimension mSurfaceSize = .(0, 0);

	public this(SDL_Renderer* renderer, TTF_Font* font)
	{
		mRenderer = renderer;
		mFont = font;
	}

	public TTF_Font* Font => mFont;
	public SDL_Renderer* Renderer => mRenderer;

	public float DpiScale
	{
		get { return mDpiScale; }
		set { mDpiScale = value; }
	}

	public Dimension SurfaceSize
	{
		get { return mSurfaceSize; }
		set { mSurfaceSize = value; }
	}

	public float GetScale() => mDpiScale;
	public Dimension GetSurfaceSize() => mSurfaceSize;

	// ---- state / transform ----

	public void PushState()
	{
		mStateStack.Add(SdlCanvasState() { Offset = mOffset, Scale = mScale });
	}

	public void PopState()
	{
		if (mStateStack.Count == 0)
			return;
		let s = mStateStack[mStateStack.Count - 1];
		mStateStack.RemoveAt(mStateStack.Count - 1);
		mOffset = s.Offset;
		mScale = s.Scale;
	}

	public void Translate(float x, float y)
	{
		mOffset = mOffset + .(x, y);
	}

	public void Scale(float x, float y)
	{
		mScale *= x;
	}

	public void Rotate(float radians)
	{
		// SDL3's 2D renderer has no primitive rotation; unsupported for now.
	}

	// ---- clip ----

	public void PushClip(Rect rect)
	{
		Rect r = ApplyRect(rect);
		SDL_Rect clip = ToSdlRect(r);
		if (mClipStack.Count > 0)
			clip = Intersect(clip, mClipStack[mClipStack.Count - 1]);
		mClipStack.Add(clip);
		SDL_SetRenderClipRect(mRenderer, &clip);
	}

	public void PopClip()
	{
		if (mClipStack.Count == 0)
			return;
		mClipStack.RemoveAt(mClipStack.Count - 1);
		if (mClipStack.Count == 0)
		{
			SDL_SetRenderClipRect(mRenderer, null);
		}
		else
		{
			SDL_Rect top = mClipStack[mClipStack.Count - 1];
			SDL_SetRenderClipRect(mRenderer, &top);
		}
	}

	// ---- fills ----

	public void FillRect(Rect rect, Paint paint)
	{
		let r = ApplyRect(rect);
		SetColor(paint.Color, paint.Opacity);
		SDL_FRect fr = .() { x = r.X, y = r.Y, w = r.Width, h = r.Height };
		SDL_RenderFillRect(mRenderer, &fr);
	}

	public void FillRoundRect(Rect rect, float radius, Paint paint)
	{
		// TODO: use SDL_RenderFillRoundedRect once the bindings expose it.
		FillRect(rect, paint);
	}

	public void FillEllipse(Rect rect, Paint paint)
	{
		// TODO: use SDL_RenderGeometry with a fan of vertices.
		FillRect(rect, paint);
	}

	public void FillPolygon(List<Point2> points, Paint paint)
	{
		// TODO: use SDL_RenderGeometry with a triangle fan.
		if (points.Count < 3)
			return;

		float minX = points[0].X;
		float minY = points[0].Y;
		float maxX = points[0].X;
		float maxY = points[0].Y;

		for (let p in points)
		{
			minX = Math.Min(minX, p.X);
			minY = Math.Min(minY, p.Y);
			maxX = Math.Max(maxX, p.X);
			maxY = Math.Max(maxY, p.Y);
		}

		FillRect(.(minX, minY, maxX - minX, maxY - minY), paint);
	}

	// ---- strokes ----

	public void StrokeRect(Rect rect, Stroke stroke)
	{
		let r = ApplyRect(rect);
		SetColor(stroke.Paint.Color, stroke.Paint.Opacity);
		SDL_FRect fr = .() { x = r.X, y = r.Y, w = r.Width, h = r.Height };
		SDL_RenderRect(mRenderer, &fr);
	}

	public void StrokeRoundRect(Rect rect, float radius, Stroke stroke)
	{
		// TODO: use SDL_RenderRoundedRect once the bindings expose it.
		StrokeRect(rect, stroke);
	}

	public void StrokeEllipse(Rect rect, Stroke stroke)
	{
		let cx = rect.X + rect.Width * 0.5f;
		let cy = rect.Y + rect.Height * 0.5f;
		float rx = rect.Width * 0.5f;
		float ry = rect.Height * 0.5f;

		int32 segments = 48;
		Point2 prev = SampleEllipse(cx, cy, rx, ry, 0);

		for (int32 i = 1; i <= segments; i++)
		{
			float angle = 6.283185307f * i / segments;
			Point2 cur = SampleEllipse(cx, cy, rx, ry, angle);
			StrokeLine(prev, cur, stroke);
			prev = cur;
		}
	}

	public void StrokeLine(Point2 a, Point2 b, Stroke stroke)
	{
		StrokeSegment(ApplyPoint(a), ApplyPoint(b), stroke);
	}

	public void StrokePolyline(List<Point2> points, bool closed, Stroke stroke)
	{
		if (points.Count < 2)
			return;

		for (let i in 0..<points.Count - 1)
			StrokeLine(points[i], points[i + 1], stroke);

		if (closed && points.Count > 2)
			StrokeLine(points[points.Count - 1], points[0], stroke);
	}

	public void StrokeArc(Rect rect, float startRadians, float sweepRadians, Stroke stroke)
	{
		let cx = rect.X + rect.Width * 0.5f;
		let cy = rect.Y + rect.Height * 0.5f;
		float rx = rect.Width * 0.5f;
		float ry = rect.Height * 0.5f;

		int32 segments = Math.Max(1, (int32)(Math.Abs(sweepRadians) / (6.283185307f / 64)));
		Point2 prev = SampleEllipse(cx, cy, rx, ry, startRadians);

		for (int32 i = 1; i <= segments; i++)
		{
			float angle = startRadians + sweepRadians * (i / (float)segments);
			Point2 cur = SampleEllipse(cx, cy, rx, ry, angle);
			StrokeLine(prev, cur, stroke);
			prev = cur;
		}
	}

	// ---- text ----

	public void DrawText(StringView text, Rect rect, TextStyle style, Paint paint)
	{
		if (text.IsEmpty)
			return;

		let cStr = text.ToScopeCStr!();
		int32 w = 0, h = 0;
		TTF_GetStringSize(mFont, cStr, 0, &w, &h);

		float x = rect.X + AlignOffsetH(rect.Width, (float)w, style.AlignH);
		float y = rect.Y + AlignOffsetV(rect.Height, (float)h, style.AlignV);
		Point2 pos = ApplyPoint(.(x, y));

		let sdlColor = SDL_Color() { r = paint.Color.R, g = paint.Color.G, b = paint.Color.B, a = (uint8)(paint.Color.A * paint.Opacity) };
		let surface = TTF_RenderText_Blended(mFont, cStr, 0, sdlColor);
		if (surface == null)
			return;
		defer SDL_DestroySurface(surface);

		let texture = SDL_CreateTextureFromSurface(mRenderer, surface);
		if (texture == null)
			return;
		defer SDL_DestroyTexture(texture);

		SDL_FRect dst = .() { x = pos.X, y = pos.Y, w = (float)surface.w * mScale, h = (float)surface.h * mScale };
		SDL_RenderTexture(mRenderer, texture, null, &dst);
	}

	public TextMetrics MeasureText(StringView text, TextStyle style)
	{
		let cStr = text.ToScopeCStr!();
		int32 w = 0, h = 0;
		TTF_GetStringSize(mFont, cStr, 0, &w, &h);
		return TextMetrics()
		{
			Width = (float)w,
			Height = (float)h,
			Ascent = (float)h,
			Descent = 0,
			LineCount = text.IsEmpty ? 0 : 1
		};
	}

	// ---- helpers ----

	void StrokeSegment(Point2 a, Point2 b, Stroke stroke)
	{
		SetColor(stroke.Paint.Color, stroke.Paint.Opacity);

		if (stroke.Dash <= 0)
		{
			SDL_RenderLine(mRenderer, a.X, a.Y, b.X, b.Y);
			return;
		}

		float dx = b.X - a.X;
		float dy = b.Y - a.Y;
		float len = Math.Sqrt(dx * dx + dy * dy);
		if (len <= 0)
			return;

		float dash = stroke.Dash;
		float gap = stroke.DashGap > 0 ? stroke.DashGap : dash;
		if (gap <= 0)
		{
			SDL_RenderLine(mRenderer, a.X, a.Y, b.X, b.Y);
			return;
		}

		float ux = dx / len;
		float uy = dy / len;
		float t = 0;
		bool on = true;

		while (t < len)
		{
			float segLen = on ? dash : gap;
			float t1 = Math.Min(t + segLen, len);
			if (on)
				SDL_RenderLine(mRenderer, a.X + ux * t, a.Y + uy * t, a.X + ux * t1, a.Y + uy * t1);
			t = t1;
			on = !on;
		}
	}

	void SetColor(Couleur color, float opacity)
	{
		SDL_SetRenderDrawColor(mRenderer, color.R, color.G, color.B, (uint8)(color.A * opacity));
	}

	Rect ApplyRect(Rect rect)
	{
		return .(
			rect.X * mScale + mOffset.X,
			rect.Y * mScale + mOffset.Y,
			rect.Width * mScale,
			rect.Height * mScale
		);
	}

	Point2 ApplyPoint(Point2 p)
	{
		return .(p.X * mScale + mOffset.X, p.Y * mScale + mOffset.Y);
	}

	Point2 SampleEllipse(float cx, float cy, float rx, float ry, float angle)
	{
		return .(cx + Math.Cos(angle) * rx, cy + Math.Sin(angle) * ry);
	}

	float AlignOffsetH(float available, float content, TextAlignH align)
	{
		switch (align)
		{
		case .Center: return (available - content) * 0.5f;
		case .Right: return available - content;
		default: return 0;
		}
	}

	float AlignOffsetV(float available, float content, TextAlignV align)
	{
		switch (align)
		{
		case .Center: return (available - content) * 0.5f;
		case .Bottom: return available - content;
		default: return 0;
		}
	}

	static SDL_Rect ToSdlRect(Rect rect)
	{
		int32 x0 = (int32)Math.Floor(rect.X);
		int32 y0 = (int32)Math.Floor(rect.Y);
		int32 x1 = (int32)Math.Ceiling(rect.Right);
		int32 y1 = (int32)Math.Ceiling(rect.Bottom);
		return .() { x = x0, y = y0, w = x1 - x0, h = y1 - y0 };
	}

	static SDL_Rect Intersect(SDL_Rect a, SDL_Rect b)
	{
		int32 x0 = Math.Max(a.x, b.x);
		int32 y0 = Math.Max(a.y, b.y);
		int32 x1 = Math.Min(a.x + a.w, b.x + b.w);
		int32 y1 = Math.Min(a.y + a.h, b.y + b.h);
		return .() { x = x0, y = y0, w = Math.Max(0, x1 - x0), h = Math.Max(0, y1 - y0) };
	}
}
