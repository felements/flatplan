/// Reads an amount typed into a text field.
///
/// A decimal comma is accepted beside the decimal point, so `500,50` and
/// `500.50` are the same amount, and the spaces around it are ignored.
/// Returns null when the text is empty or no number. The caller decides
/// what else an amount must be (positive, finite) for its field.
double? parseAmount(String text) =>
    double.tryParse(text.trim().replaceAll(',', '.'));
