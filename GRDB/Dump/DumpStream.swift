/// A text output stream suited for printing database content.
///
/// [**🔥 EXPERIMENTAL**](https://github.com/groue/GRDB.swift/blob/master/README.md#what-are-experimental-features)
public struct DumpStream {
    var base: any TextOutputStream
    var needsMarginLine = false

    init(_ base: (any TextOutputStream)?) {
        self.base = base ?? StandardOutputStream()
    }
}

extension DumpStream: TextOutputStream {
    public mutating func write(_ string: String) {
        if needsMarginLine && !string.isEmpty {
            needsMarginLine = false
            if string.first != "\n" {
                base.write("\n")
            }
        }
        base.write(string)
    }
}

extension DumpStream {

    /// Will write `"\n"` before the next non-empty string.
    public mutating func margin() {
        needsMarginLine = true
    }
}
