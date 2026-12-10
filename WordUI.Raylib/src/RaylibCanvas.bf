using System;
using System.Collections;

using RaylibBeef;
using static RaylibBeef.Raylib;

namespace WordUI.Raylib;

// 2D affine transform used to apply ICanvas translate/scale/rotate in software.
// Raylib's scissor and rectangle helpers are axis-aligned, so we transform points
// ourselves instead of relying on rlgl matrix state.
struct CanvasTransform2D
{
	public float m00, m01, m02;
	public float m10, m11, m12;

	public static CanvasTransform2D Identity()
	{
		return CanvasTransform2D() { m00 = 1, m11 = 1 };
	}

	public static CanvasTransform2D Translate(float x, float y)
	{
		return CanvasTransform2D() { m00 = 1, m11 = 1, m02 = x, m12 = y };
	}

	public static CanvasTransform2D Scale(float x, float y)
	{
		return CanvasTransform2D() { m00 = x, m11 = y };
	}

	public static CanvasTransform2D Rotate(float radians)
	{
		let c = Math.Cos(radians);
		let s = Math.Sin(radians);
		return CanvasTransform2D() { m00 = c, m01 = -s, m10 = s, m11 = c };
	}

	public static CanvasTransform2D Multiply(CanvasTransform2D a, CanvasTransform2D b)
	{
		return CanvasTransform2D()
		{
			m00 = a.m00 * b.m00 + a.m01 * b.m10,
			m01 = a.m00 * b.m01 + a.m01 * b.m11,
			m02 = a.m00 * b.m02 + a.m01 * b.m12 + a.m02,
			m10 = a.m10 * b.m00 + a.m11 * b.m10,
			m11 = a.m10 * b.m01 + a.m11 * b.m11,
			m12 = a.m10 * b.m02 + a.m11 * b.m12 + a.m12
		};
	}

	public Point2 Apply(Point2 p)
	{
		return .(
			m00 * p.X + m01 * p.Y + m02,
			m10 * p.X + m11 * p.Y + m12
		);
	}

	public bool IsAxisAligned => m01 == 0 && m10 == 0;

	public float ScaleX() => Math.Sqrt(m00 * m00 + m10 * m10);
	public float ScaleY() => Math.Sqrt(m01 * m01 + m11 * m11);
}

public class RaylibCanvas : ICanvas
{
	Font mFont;
	float mFontSize;
	List<Rectangle> mClipStack = new .() ~ delete _;
	List<CanvasTransform2D> mTransformStack = new .() ~ delete _;
	CanvasTransform2D mTransform = CanvasTransform2D.Identity();
	float mScale = 1;
	Dimension mSurfaceSize = .(0, 0);

	const float TextSpacing = 2;
	const float RadToDeg = 57.29577951f;
	const float TwoPi = 6.283185307f;

	public this(Font font, float fontSize)
	{
		mFont = font;
		mFontSize = fontSize;
	}

	public float DpiScale
	{
		get { return mScale; }
		set { mScale = value; }
	}

	public Dimension SurfaceSize
	{
		get { return mSurfaceSize; }
		set { mSurfaceSize = value; }
	}

	public float GetScale() => mScale;

	public Dimension GetSurfaceSize() => mSurfaceSize;

	// ---- state / transform ----

	public void PushState()
	{
		mTransformStack.Add(mTransform);
	}

	public void PopState()
	{
		if (mTransformStack.Count == 0)
			return;
		mTransform = mTransformStack[mTransformStack.Count - 1];
		mTransformStack.RemoveAt(mTransformStack.Count - 1);
	}

	public void Translate(float x, float y)
	{
		mTransform = CanvasTransform2D.Multiply(CanvasTransform2D.Translate(x, y), mTransform);
	}

	public void Scale(float x, float y)
	{
		mTransform = CanvasTransform2D.Multiply(CanvasTransform2D.Scale(x, y), mTransform);
	}

	public void Rotate(float radians)
	{
		mTransform = CanvasTransform2D.Multiply(CanvasTransform2D.Rotate(radians), mTransform);
	}

	// ---- clip ----

	public void PushClip(Rect rect)
	{
		Rect r = TransformRectAABB(rect);
		Rectangle clip = ToRaylibRect(r);
		if (mClipStack.Count > 0)
			clip = Intersect(clip, mClipStack[mClipStack.Count - 1]);
		mClipStack.Add(clip);
		BeginScissor(clip);
	}

	public void PopClip()
	{
		if (mClipStack.Count == 0)
			return;
		mClipStack.RemoveAt(mClipStack.Count - 1);
		EndScissorMode();
		if (mClipStack.Count > 0)
			BeginScissor(mClipStack[mClipStack.Count - 1]);
	}

	// ---- fills ----

	public void FillRect(Rect rect, Paint paint)
	{
		if (!mTransform.IsAxisAligned)
		{
			// Rotated rectangle: rasterize as two triangles. Gradient falls back to solid.
			let p0 = mTransform.Apply(.(rect.X, rect.Y));
			let p1 = mTransform.Apply(.(rect.Right, rect.Y));
			let p2 = mTransform.Apply(.(rect.Right, rect.Bottom));
			let p3 = mTransform.Apply(.(rect.X, rect.Bottom));
			let color = ColorOf(paint.Color, paint.Opacity);
			DrawTriangle(ToRaylib(p0), ToRaylib(p1), ToRaylib(p2), color);
			DrawTriangle(ToRaylib(p0), ToRaylib(p2), ToRaylib(p3), color);
			return;
		}

		Rectangle r = ToRaylibRect(TransformRectAABB(rect));

		if (paint.Kind == .LinearGradient)
		{
			let cTL = ColorOf(GradientAt(rect, paint, .(rect.X, rect.Y)), paint.Opacity);
			let cBL = ColorOf(GradientAt(rect, paint, .(rect.X, rect.Bottom)), paint.Opacity);
			let cTR = ColorOf(GradientAt(rect, paint, .(rect.Right, rect.Y)), paint.Opacity);
			let cBR = ColorOf(GradientAt(rect, paint, .(rect.Right, rect.Bottom)), paint.Opacity);
			DrawRectangleGradientEx(r, cTL, cBL, cTR, cBR);
		}
		else
		{
			DrawRectangleRec(r, ColorOf(paint.Color, paint.Opacity));
		}
	}

	public void FillRoundRect(Rect rect, float radius, Paint paint)
	{
		if (paint.Kind != .Solid || !mTransform.IsAxisAligned)
		{
			FillRect(rect, paint);
			return;
		}

		Rectangle r = ToRaylibRect(TransformRectAABB(rect));
		DrawRectangleRounded(r, Roundness(r, radius), 32, ColorOf(paint.Color, paint.Opacity));
	}

	public void FillEllipse(Rect rect, Paint paint)
	{
		let cx = rect.X + rect.Width * 0.5f;
		let cy = rect.Y + rect.Height * 0.5f;
		let center = mTransform.Apply(.(cx, cy));
		float rx = rect.Width * 0.5f * mTransform.ScaleX();
		float ry = rect.Height * 0.5f * mTransform.ScaleY();

		DrawEllipse(
			(int32)Math.Round(center.X),
			(int32)Math.Round(center.Y),
			rx, ry,
			ColorOf(paint.Color, paint.Opacity)
		);
	}

	public void FillPolygon(List<Point2> points, Paint paint)
	{
		if (points.Count < 3)
			return;

		let color = ColorOf(paint.Color, paint.Opacity);
		let p0 = mTransform.Apply(points[0]);

		for (let i in 1..<points.Count - 1)
		{
			let p1 = mTransform.Apply(points[i]);
			let p2 = mTransform.Apply(points[i + 1]);
			DrawTriangle(ToRaylib(p0), ToRaylib(p1), ToRaylib(p2), color);
		}
	}

	// ---- strokes ----

	public void StrokeRect(Rect rect, Stroke stroke)
	{
		if (mTransform.IsAxisAligned && stroke.Dash <= 0)
		{
			DrawRectangleLinesEx(ToRaylibRect(TransformRectAABB(rect)), stroke.Width, ColorOf(stroke.Paint.Color, stroke.Paint.Opacity));
			return;
		}

		StrokeLine(.(rect.X, rect.Y), .(rect.Right, rect.Y), stroke);
		StrokeLine(.(rect.Right, rect.Y), .(rect.Right, rect.Bottom), stroke);
		StrokeLine(.(rect.Right, rect.Bottom), .(rect.X, rect.Bottom), stroke);
		StrokeLine(.(rect.X, rect.Bottom), .(rect.X, rect.Y), stroke);
	}

	public void StrokeRoundRect(Rect rect, float radius, Stroke stroke)
	{
		if (mTransform.IsAxisAligned && stroke.Dash <= 0)
		{
			Rectangle r = ToRaylibRect(TransformRectAABB(rect));
			DrawRectangleRoundedLinesEx(r, Roundness(r, radius), 32, stroke.Width, ColorOf(stroke.Paint.Color, stroke.Paint.Opacity));
			return;
		}

		// Dashed or rotated rounded rectangles fall back to a straight-edge outline.
		StrokeRect(rect, stroke);
	}

	public void StrokeEllipse(Rect rect, Stroke stroke)
	{
		let cx = rect.X + rect.Width * 0.5f;
		let cy = rect.Y + rect.Height * 0.5f;
		float rx = rect.Width * 0.5f;
		float ry = rect.Height * 0.5f;

		int32 segments = 48;
		Vector2 prev = ToRaylib(mTransform.Apply(SampleEllipse(cx, cy, rx, ry, 0)));

		for (int32 i = 1; i <= segments; i++)
		{
			float angle = TwoPi * i / segments;
			Vector2 cur = ToRaylib(mTransform.Apply(SampleEllipse(cx, cy, rx, ry, angle)));
			StrokeSegment(prev, cur, stroke);
			prev = cur;
		}
	}

	public void StrokeLine(Point2 a, Point2 b, Stroke stroke)
	{
		StrokeSegment(ToRaylib(mTransform.Apply(a)), ToRaylib(mTransform.Apply(b)), stroke);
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

		int32 segments = Math.Max(1, (int32)(Math.Abs(sweepRadians) / (TwoPi / 64)));
		Vector2 prev = ToRaylib(mTransform.Apply(SampleEllipse(cx, cy, rx, ry, startRadians)));

		for (int32 i = 1; i <= segments; i++)
		{
			float angle = startRadians + sweepRadians * (i / (float)segments);
			Vector2 cur = ToRaylib(mTransform.Apply(SampleEllipse(cx, cy, rx, ry, angle)));
			StrokeSegment(prev, cur, stroke);
			prev = cur;
		}
	}

	// ---- text ----

	public void DrawText(StringView text, Rect rect, TextStyle style, Paint paint)
	{
		if (text.IsEmpty)
			return;

		let size = style.Size > 0 ? style.Size : mFontSize;
		let measured = MeasureSingle(text, size);

		float x = rect.X + AlignOffsetH(rect.Width, measured.x, style.AlignH);
		float y = rect.Y + AlignOffsetV(rect.Height, measured.y, style.AlignV);

		let color = ColorOf(paint.Color, paint.Opacity);
		let cStr = text.ToScopeCStr!();

		if (mTransform.IsAxisAligned)
		{
			let pos = ToRaylib(mTransform.Apply(.(x, y)));
			DrawTextEx(mFont, cStr, pos, size * mTransform.ScaleX(), TextSpacing, color);
		}
		else
		{
			let pos = ToRaylib(mTransform.Apply(.(x, y)));
			float rotationDeg = Math.Atan2(mTransform.m10, mTransform.m00) * RadToDeg;
			DrawTextPro(mFont, cStr, pos, Vector2(0, 0), rotationDeg, size * mTransform.ScaleX(), TextSpacing, color);
		}
	}

	public TextMetrics MeasureText(StringView text, TextStyle style)
	{
		let size = style.Size > 0 ? style.Size : mFontSize;
		let v = MeasureSingle(text, size);
		return TextMetrics()
		{
			Width = v.x,
			Height = v.y,
			Ascent = v.y,
			Descent = 0,
			LineCount = text.IsEmpty ? 0 : 1
		};
	}

	// ---- helpers ----

	void StrokeSegment(Vector2 a, Vector2 b, Stroke stroke)
	{
		let color = ColorOf(stroke.Paint.Color, stroke.Paint.Opacity);

		if (stroke.Dash <= 0)
		{
			DrawLineEx(a, b, stroke.Width, color);
			return;
		}

		float dx = b.x - a.x;
		float dy = b.y - a.y;
		float len = Math.Sqrt(dx * dx + dy * dy);
		if (len <= 0)
			return;

		float dash = stroke.Dash;
		float gap = stroke.DashGap > 0 ? stroke.DashGap : dash;
		if (gap <= 0)
		{
			DrawLineEx(a, b, stroke.Width, color);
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
			{
				DrawLineEx(
					Vector2(a.x + ux * t, a.y + uy * t),
					Vector2(a.x + ux * t1, a.y + uy * t1),
					stroke.Width, color);
			}
			t = t1;
			on = !on;
		}
	}

	Vector2 MeasureSingle(StringView text, float size)
	{
		let cStr = text.ToScopeCStr!();
		return MeasureTextEx(mFont, cStr, size, TextSpacing);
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

	Point2 SampleEllipse(float cx, float cy, float rx, float ry, float angle)
	{
		return .(cx + Math.Cos(angle) * rx, cy + Math.Sin(angle) * ry);
	}

	Couleur GradientAt(Rect rect, Paint paint, Point2 p)
	{
		float dx = paint.End.X - paint.Start.X;
		float dy = paint.End.Y - paint.Start.Y;
		float lenSq = dx * dx + dy * dy;

		float t = 0;
		if (lenSq > 0)
			t = Math.Clamp(((p.X - paint.Start.X) * dx + (p.Y - paint.Start.Y) * dy) / lenSq, 0, 1);

		return Couleur.Lerp(paint.Color, paint.EndColor, t);
	}

	Rect TransformRectAABB(Rect rect)
	{
		let p0 = mTransform.Apply(.(rect.X, rect.Y));
		let p1 = mTransform.Apply(.(rect.Right, rect.Y));
		let p2 = mTransform.Apply(.(rect.Right, rect.Bottom));
		let p3 = mTransform.Apply(.(rect.X, rect.Bottom));

		float minX = Math.Min(Math.Min(p0.X, p1.X), Math.Min(p2.X, p3.X));
		float minY = Math.Min(Math.Min(p0.Y, p1.Y), Math.Min(p2.Y, p3.Y));
		float maxX = Math.Max(Math.Max(p0.X, p1.X), Math.Max(p2.X, p3.X));
		float maxY = Math.Max(Math.Max(p0.Y, p1.Y), Math.Max(p2.Y, p3.Y));

		return .(minX, minY, maxX - minX, maxY - minY);
	}

	static float Roundness(Rectangle r, float radius)
	{
		float diameter = Math.Min(r.width, r.height);
		return diameter > 0 ? Math.Clamp(radius * 2 / diameter, 0, 1) : 0;
	}

	static Rectangle ToRaylibRect(Rect rect)
	{
		return .(rect.X, rect.Y, rect.Width, rect.Height);
	}

	static Vector2 ToRaylib(Point2 p)
	{
		return .(p.X, p.Y);
	}

	static RaylibBeef.Color ColorOf(WordUI.Couleur color, float opacity)
	{
		return .(color.R, color.G, color.B, (uint8)(color.A * opacity));
	}

	static Rectangle Intersect(Rectangle a, Rectangle b)
	{
		float x0 = Math.Max(a.x, b.x);
		float y0 = Math.Max(a.y, b.y);
		float x1 = Math.Min(a.x + a.width, b.x + b.width);
		float y1 = Math.Min(a.y + a.height, b.y + b.height);
		return .(x0, y0, Math.Max(0, x1 - x0), Math.Max(0, y1 - y0));
	}

	static void BeginScissor(Rectangle clip)
	{
		int32 x0 = (int32)Math.Floor(clip.x);
		int32 y0 = (int32)Math.Floor(clip.y);
		int32 x1 = (int32)Math.Ceiling(clip.x + clip.width);
		int32 y1 = (int32)Math.Ceiling(clip.y + clip.height);
		BeginScissorMode(x0, y0, x1 - x0, y1 - y0);
	}
}
