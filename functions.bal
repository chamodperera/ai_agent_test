// Renders LaTeX expressions in the text for proper display
// Converts \( ... \) to $ ... $ for inline math
// Converts \[ ... \] to $ ... $ for display math
function renderLatex(string text) returns string {
    string result = text;

    // Convert display math: \[ ... \] to $ ... $
    string:RegExp displayMathOpen = re `\\\[`;
    result = displayMathOpen.replaceAll(result, "$");
    string:RegExp displayMathClose = re `\\\]`;
    result = displayMathClose.replaceAll(result, "$");

    // Convert inline math: \( ... \) to $ ... $
    string:RegExp inlineMathOpen = re `\\\(`;
    result = inlineMathOpen.replaceAll(result, "$");
    string:RegExp inlineMathClose = re `\\\)`;
    result = inlineMathClose.replaceAll(result, "$");

    return result;
}
