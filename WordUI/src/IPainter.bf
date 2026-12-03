using System;

namespace WordUI;

public interface IPainter
{
	void PushClip(Rect rect);
	void PopClip();
	void FillRect(Rect rect, Couleur color);
	void FillRoundRect(Rect rect, float radius, Couleur color);
	void DrawRect(Rect rect, Couleur color);
	void DrawRoundRect(Rect rect, float radius, float width, Couleur color);
	void DrawText(StringView text, float x, float y, Couleur color);
	Dimension MeasureText(StringView text);
}