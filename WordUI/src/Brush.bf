namespace WordUI;

public interface Brush {}

public class SolidBrush: Brush, this(int Color);
