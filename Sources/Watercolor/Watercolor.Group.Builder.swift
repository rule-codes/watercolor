extension Watercolor.Group {

    /// Collects the paintings a body declares, with `if`, `switch` and `for`.
    @resultBuilder
    public enum Builder {
        public static func buildExpression(_ painting: some Watercolor.Painting) -> Watercolor.Group {
            Watercolor.Group(painting)
        }

        public static func buildExpression<Painting: Watercolor.Painting & Hashable>(_ painting: Painting) -> Watercolor.Group {
            Watercolor.Group(painting)
        }

        public static func buildExpression(_ group: Watercolor.Group) -> Watercolor.Group {
            group
        }

        public static func buildBlock(_ groups: Watercolor.Group...) -> Watercolor.Group {
            Watercolor.Group(groups.flatMap(\.parts))
        }

        public static func buildOptional(_ group: Watercolor.Group?) -> Watercolor.Group {
            group ?? Watercolor.Group()
        }

        public static func buildEither(first group: Watercolor.Group) -> Watercolor.Group {
            group
        }

        public static func buildEither(second group: Watercolor.Group) -> Watercolor.Group {
            group
        }

        public static func buildArray(_ groups: [Watercolor.Group]) -> Watercolor.Group {
            Watercolor.Group(groups.flatMap(\.parts))
        }

        public static func buildLimitedAvailability(_ group: Watercolor.Group) -> Watercolor.Group {
            group
        }
    }
}
