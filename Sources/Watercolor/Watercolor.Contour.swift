public import Geometry
import Noise
import Numeric
public import Picture
import Threefry
import Vector

extension Watercolor {

    public enum Contour {}
}

extension Watercolor.Contour {

    public static func sample(
        _ points: [Picture.Plane.Point<2>],
        sampling: Sampling = .smooth,
        closure: Picture.Plane.Polyline.Closure,
        step: Double = 2.5
    ) -> [Picture.Plane.Point<2>] {
        switch sampling {
        case .smooth:
            return Picture.Plane.Polyline.catmullRom(points, closure: closure, step: step)

        case .linear:
            return Picture.Plane.Polyline.subdivided(points, closure: closure, step: step)
        }
    }
}
