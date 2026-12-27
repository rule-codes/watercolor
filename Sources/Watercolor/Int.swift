extension Int {
    package func portion(_ share: Double) -> Int {
        let part = Double(self) * share
        guard part >= 1 else { return 0 }
        guard part < Double(self) else { return self }
        return Int(part)
    }
}
