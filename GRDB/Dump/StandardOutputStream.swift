/// A TextOutputStream that prints to standard output
struct StandardOutputStream: TextOutputStream {
}

extension StandardOutputStream {
    func write(_ string: String) {
        print(string, terminator: "")
    }
}
