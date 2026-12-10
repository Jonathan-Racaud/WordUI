using System;
using System.Collections;

namespace WordUI;

// The drawing surface abstraction. Concrete backends (Raylib, SDL, ...) implement
// this to render rectangles, ellipses, lines, polygons, arcs and text.
//
// Coordinate space: all geometry is in layout space (floats). The canvas keeps a
// current 2D transform (translate/scale/rotate) applied to every draw call;
// PushState/PopState save and restore it. Clip regions are axis-aligned rects in
// the current space.
public interface ICanvas
{
	// ---- state / transform ----
	void PushState();
	void PopState();
	void Translate(float x, float y);
	void Scale(float x, float y);
	void Rotate(float radians);

	// ---- clip ----
	void PushClip(Rect rect);
	void PopClip();

	// ---- fills ----
	void FillRect(Rect rect, Paint paint);
	void FillRoundRect(Rect rect, float radius, Paint paint);
	void FillEllipse(Rect rect, Paint paint);
	void FillPolygon(List<Point2> points, Paint paint);

	// ---- strokes ----
	void StrokeRect(Rect rect, Stroke stroke);
	void StrokeRoundRect(Rect rect, float radius, Stroke stroke);
	void StrokeEllipse(Rect rect, Stroke stroke);
	void StrokeLine(Point2 a, Point2 b, Stroke stroke);
	void StrokePolyline(List<Point2> points, bool closed, Stroke stroke);
	void StrokeArc(Rect rect, float startRadians, float sweepRadians, Stroke stroke);

	// ---- text ----
	void DrawText(StringView text, Rect rect, TextStyle style, Paint paint);
	TextMetrics MeasureText(StringView text, TextStyle style);

	// ---- context ----
	float GetScale();
	Dimension GetSurfaceSize();
}
