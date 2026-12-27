import Picture
import Watercolor

enum Outline {
    static func of(_ sheet: Watercolor.Sheet) -> String {
        let lists: [(String, [Picture.Element])] = [
            ("back", sheet.back), ("lifts", sheet.lifts), ("reserves", sheet.reserves), ("front", sheet.front), ("lights", sheet.lights),
            ("glows", sheet.glows), ("ink", sheet.ink), ("faint", sheet.faint), ("cuts", sheet.cuts),
            ("lasting ink", sheet.lasting.ink), ("lasting faint", sheet.lasting.faint),
        ]
        return lists.filter { !$0.1.isEmpty }.flatMap { [$0.0] + of($0.1, depth: 1) }.joined(separator: "\n")
    }

    static func of(_ elements: [Picture.Element]) -> String { of(elements, depth: 0).joined(separator: "\n") }

    static func of(_ elements: [Picture.Element], depth: Int) -> [String] {
        elements.flatMap { element -> [String] in
            let indent = String(repeating: "  ", count: depth)
            switch element {
            case .shape(let shape):
                let lines = shape.path.subpaths.reduce(0) { $0 + $1.segments.count }
                let box = shape.path.boundingBox.map { [$0.llx.underlying, $0.lly.underlying, $0.urx.underlying, $0.ury.underlying].map(number).joined(separator: " ") } ?? "nowhere"
                let place = "\(lines) lines in \(box)"
                if let stroke = shape.stroke { return [indent + "stroke \(number(stroke.pen.width.underlying)) \(paint(stroke.paint)), " + place] }
                guard let fill = shape.fill else { return [indent + "bare " + place] }
                guard case .image(let image) = fill.paint, case .drawing(let source) = image.content else { return [indent + "fill \(paint(fill.paint)), " + place] }
                return [indent + "image, " + place] + source.pictures.flatMap { of($0.elements, depth: depth + 1) }

            case .group(let group):
                let transform = [(0, 0), (0, 1), (0, 2), (1, 0), (1, 1), (1, 2)].map { number(group.transform[$0.0, $0.1]) }.joined(separator: " ")
                return [indent + "group \(transform)"] + of(group.content.elements, depth: depth + 1)

            case .layer(let layer):
                return [indent + "layer \(number(Double(layer.opacity))) \(layer.blend) \(layer.operator)" + layer.effects.map(effect).joined()] + of(layer.content.elements, depth: depth + 1)

            case .sprites, .scene, .pane: return [indent + "other"]
            }
        }
    }

    static func paint(_ paint: Picture.Paint) -> String {
        switch paint {
        case .solid(let color): "solid \(number(Double(color.alpha)))"
        case .radial(let radial): "falloff \(number(Double(radial.gradient.pixel(at: 0).alpha))) of \(number(radial.radius))"
        case .linear, .image: "other"
        }
    }

    static func effect(_ effect: Picture.Effect) -> String {
        switch effect {
        case .blur(let blur): ", blur \(number(blur.deviation))"
        case .grain(let grain): ", grain \(number(grain.amount)) \(number(grain.size))"
        case .displacement(let displacement): ", displacement \(number(displacement.amplitude))"
        default: ", other"
        }
    }

    static func number(_ value: Double) -> String {
        guard value.magnitude < 1e6 else { return "\(value)" }
        return "\((value * 100).rounded() / 100 + 0)"
    }
}
