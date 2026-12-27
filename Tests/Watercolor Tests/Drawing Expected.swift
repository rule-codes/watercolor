extension `Drawing Tests` {
    static let expected: [Form: String] = [
        .`wash without a pool`: """
        back
          layer 1.0 multiply source-over, displacement 1.8
            layer 1.0 normal source-over, grain 0.12 2.5, grain 0.08 8.0, blur 0.6
              fill solid 0.5, 51 lines in 13.61 13.44 63.38 65.0
              fill solid 0.15, 51 lines in 12.48 13.79 66.15 65.15
              layer 1.0 normal destination-in
                fill solid 1.0, 51 lines in 13.61 13.44 63.38 65.0
        """,
        .wash: """
        back
          layer 1.0 multiply source-over, displacement 1.8
            layer 1.0 normal source-over, grain 0.12 2.5, grain 0.08 8.0, blur 0.6
              fill solid 0.5, 51 lines in 13.61 13.44 63.38 65.0
              fill solid 0.15, 51 lines in 12.48 13.79 66.15 65.15
              stroke 1.6 solid 0.17, 51 lines in 12.48 13.79 66.15 65.15
              fill falloff 0.17 of 11.68, 4 lines in 27.9 49.77 51.25 73.12
              fill falloff 0.14 of 15.44, 4 lines in 27.57 27.69 58.45 58.58
              fill falloff 0.11 of 12.13, 4 lines in 20.02 47.47 44.28 71.73
              stroke 7.0 solid 0.28, 51 lines in 13.61 13.44 63.38 65.0
              stroke 2.6 solid 0.55, 51 lines in 13.61 13.44 63.38 65.0
              layer 1.0 normal destination-in
                fill solid 1.0, 51 lines in 13.61 13.44 63.38 65.0
        """,
        .`wash laid soft`: """
        back
          layer 1.0 multiply source-over, displacement 1.8
            layer 1.0 normal source-over, grain 0.12 2.5, grain 0.08 8.0, blur 1.8
              fill solid 0.5, 51 lines in 13.61 13.44 63.38 65.0
              fill solid 0.15, 51 lines in 12.48 13.79 66.15 65.15
              stroke 1.6 solid 0.09, 51 lines in 12.48 13.79 66.15 65.15
              stroke 7.0 solid 0.14, 51 lines in 13.61 13.44 63.38 65.0
              stroke 2.6 solid 0.28, 51 lines in 13.61 13.44 63.38 65.0
              layer 1.0 normal destination-in
                fill solid 1.0, 51 lines in 13.61 13.44 63.38 65.0
            layer 1.0 normal source-over, blur 0.6
              stroke 2.6 solid 0.14, 51 lines in 13.61 13.44 63.38 65.0
              layer 1.0 normal destination-in
                fill solid 1.0, 51 lines in 13.61 13.44 63.38 65.0
        """,
        .`closed line`: """
        ink
          fill solid 0.9, 205 lines in 14.01 12.34 66.07 67.16
        """,
        .`line without gaps`: """
        ink
          fill solid 0.82, 253 lines in 0.05 28.37 200.07 50.73
        """,
        .line: """
        ink
          fill solid 0.79, 205 lines in 0.05 28.37 169.25 50.73
          fill solid 0.8, 39 lines in 176.71 45.15 200.06 50.7
          fill solid 0.82, 133 lines in -0.04 78.93 104.89 100.63
          fill solid 0.77, 65 lines in 111.67 78.8 169.14 93.68
          fill solid 0.88, 43 lines in 173.97 92.88 200.04 100.76
          fill solid 0.89, 117 lines in 0.0 129.54 91.8 150.46
          fill solid 0.8, 47 lines in 98.31 129.19 139.09 134.58
          fill solid 0.86, 77 lines in 144.55 134.73 199.88 151.29
        faint
          fill solid 0.54, 23 lines in 0.79 144.78 12.42 148.36
          fill solid 0.54, 15 lines in 114.82 133.01 127.43 135.62
        """,
        .`faint line`: """
        faint
          fill solid 0.82, 253 lines in 0.05 28.37 200.07 50.73
          fill solid 0.88, 253 lines in -0.04 78.88 200.11 100.86
          fill solid 0.8, 253 lines in 0.0 128.54 199.9 151.4
        """,
        .band: """
        back
          layer 1.0 multiply source-over, displacement 1.8
            layer 1.0 normal source-over, grain 0.12 2.5, grain 0.08 8.0, blur 0.6
              fill solid 0.5, 11 lines in -0.56 -0.18 3.75 19.93
              fill solid 0.15, 11 lines in -4.13 1.17 6.68 19.26
              stroke 1.6 solid 0.17, 11 lines in -4.13 1.17 6.68 19.26
              fill falloff 0.18 of 3.83, 4 lines in -2.38 1.97 5.27 9.63
              stroke 7.0 solid 0.28, 11 lines in -0.56 -0.18 3.75 19.93
              stroke 2.6 solid 0.55, 11 lines in -0.56 -0.18 3.75 19.93
              layer 1.0 normal destination-in
                fill solid 1.0, 11 lines in -0.56 -0.18 3.75 19.93
          layer 1.0 multiply source-over, displacement 1.8
            layer 1.0 normal source-over, grain 0.12 2.5, grain 0.08 8.0, blur 0.6
              fill solid 0.5, 15 lines in 1.12 1.54 5.26 21.18
              fill solid 0.15, 15 lines in -2.29 -0.02 9.4 20.49
              stroke 1.6 solid 0.17, 15 lines in -2.29 -0.02 9.4 20.49
              fill falloff 0.19 of 4.72, 4 lines in -3.2 15.84 6.24 25.27
              stroke 7.0 solid 0.28, 15 lines in 1.12 1.54 5.26 21.18
              stroke 2.6 solid 0.55, 15 lines in 1.12 1.54 5.26 21.18
              layer 1.0 normal destination-in
                fill solid 1.0, 15 lines in 1.12 1.54 5.26 21.18
        """,
        .`lifted path`: """
        reserves
          layer 0.5 normal source-over, blur 2.0
            fill solid 1.0, 101 lines in -0.84 22.29 202.09 59.78
        front
          layer 1.0 multiply source-over, displacement 1.8
            layer 1.0 normal source-over, grain 0.12 2.5, grain 0.08 8.0, blur 0.6
              fill solid 0.51, 107 lines in -1.87 21.18 200.96 59.05
              fill solid 0.15, 107 lines in 5.41 22.72 192.17 59.35
              stroke 1.6 solid 0.3, 107 lines in 5.41 22.72 192.17 59.35
              fill falloff 0.19 of 35.61, 4 lines in 84.24 19.95 155.46 91.17
              fill falloff 0.24 of 69.25, 4 lines in 106.52 -10.69 245.02 127.8
              fill falloff 0.24 of 40.65, 4 lines in 19.01 0.91 100.3 82.2
              fill falloff 0.11 of 77.58, 4 lines in 7.5 -18.57 162.66 136.59
              fill falloff 0.24 of 47.82, 4 lines in 43.44 -7.65 139.08 87.99
              fill falloff 0.12 of 78.46, 4 lines in 101.36 -30.42 258.28 126.5
              stroke 7.0 solid 0.48, 107 lines in -1.87 21.18 200.96 59.05
              stroke 2.6 solid 0.95, 107 lines in -1.87 21.18 200.96 59.05
              layer 1.0 normal destination-in
                fill solid 1.0, 107 lines in -1.87 21.18 200.96 59.05
          layer 1.0 multiply source-over, displacement 1.8
            layer 1.0 normal source-over, grain 0.12 2.5, grain 0.08 8.0, blur 0.6
              fill solid 0.24, 37 lines in 120.24 27.74 182.5 46.51
              fill solid 0.07, 37 lines in 121.07 25.74 180.54 47.12
              stroke 1.6 solid 0.08, 37 lines in 121.07 25.74 180.54 47.12
              fill falloff 0.12 of 18.75, 4 lines in 103.21 25.4 140.72 62.91
              stroke 7.0 solid 0.13, 37 lines in 120.24 27.74 182.5 46.51
              stroke 2.6 solid 0.26, 37 lines in 120.24 27.74 182.5 46.51
              layer 1.0 normal destination-in
                fill solid 1.0, 37 lines in 120.24 27.74 182.5 46.51
          layer 1.0 multiply source-over, displacement 1.8
            layer 1.0 normal source-over, grain 0.12 2.5, grain 0.08 8.0, blur 0.6
              fill solid 0.22, 43 lines in 23.84 26.75 96.29 44.31
              fill solid 0.07, 43 lines in 30.62 24.05 94.75 44.84
              stroke 1.6 solid 0.08, 43 lines in 30.62 24.05 94.75 44.84
              fill falloff 0.1 of 19.52, 4 lines in 70.99 19.21 110.04 58.25
              stroke 7.0 solid 0.12, 43 lines in 23.84 26.75 96.29 44.31
              stroke 2.6 solid 0.24, 43 lines in 23.84 26.75 96.29 44.31
              layer 1.0 normal destination-in
                fill solid 1.0, 43 lines in 23.84 26.75 96.29 44.31
          layer 1.0 multiply source-over, displacement 1.8
            layer 1.0 normal source-over, grain 0.12 2.5, grain 0.08 8.0, blur 0.6
              fill solid 0.3, 35 lines in 73.07 29.82 135.28 40.02
              fill solid 0.09, 35 lines in 73.77 27.04 131.24 41.49
              stroke 1.6 solid 0.11, 35 lines in 73.77 27.04 131.24 41.49
              fill falloff 0.12 of 15.43, 4 lines in 103.53 17.79 134.39 48.65
              stroke 7.0 solid 0.17, 35 lines in 73.07 29.82 135.28 40.02
              stroke 2.6 solid 0.33, 35 lines in 73.07 29.82 135.28 40.02
              layer 1.0 normal destination-in
                fill solid 1.0, 35 lines in 73.07 29.82 135.28 40.02
        """,
        .part: """
        back
          layer 1.0 normal destination-out
            fill solid 1.0, 63 lines in 15.0 15.0 65.0 65.0
        front
          layer 1.0 normal destination-out
            fill solid 1.0, 63 lines in 15.0 15.0 65.0 65.0
          layer 1.0 multiply source-over, displacement 1.8
            layer 1.0 normal source-over, grain 0.12 2.5, grain 0.08 8.0, blur 0.6
              fill solid 0.6, 51 lines in 14.66 14.62 64.3 64.8
              fill solid 0.18, 51 lines in 13.62 14.89 65.79 65.26
              stroke 1.6 solid 0.21, 51 lines in 13.62 14.89 65.79 65.26
              fill falloff 0.21 of 11.68, 4 lines in 28.81 50.62 52.17 73.97
              stroke 7.0 solid 0.33, 51 lines in 14.66 14.62 64.3 64.8
              stroke 2.6 solid 0.66, 51 lines in 14.66 14.62 64.3 64.8
              layer 1.0 normal destination-in
                fill solid 1.0, 51 lines in 14.66 14.62 64.3 64.8
        lights
          layer 1.0 normal destination-out
            fill solid 1.0, 63 lines in 15.0 15.0 65.0 65.0
        ink
          layer 1.0 normal destination-out
            fill solid 1.0, 63 lines in 15.0 15.0 65.0 65.0
          fill solid 0.77, 75 lines in 18.39 13.05 64.75 35.12
          fill solid 0.85, 61 lines in 29.29 40.97 64.5 65.89
          fill solid 0.88, 59 lines in 13.17 19.1 22.74 62.37
        faint
          layer 1.0 normal destination-out
            fill solid 1.0, 63 lines in 15.0 15.0 65.0 65.0
        cuts
          fill solid 1.0, 63 lines in 15.0 15.0 65.0 65.0
        """,
        .`lit shape`: """
        lights
          fill solid 1.0, 3 lines in 20.0 20.0 60.0 60.0
          layer 1.0 normal source-over, blur 2.0
            fill solid 1.0, 3 lines in 20.0 20.0 60.0 60.0
        """,
        .dot: """
        ink
          fill solid 0.9, 20 lines in 18.18 18.21 21.76 21.97
        """,
        .paper: """
        fill solid 1.0, 3 lines in 0.0 0.0 100.0 100.0
        layer 1.0 normal source-over
          fill falloff 0.55 of 83.33, 4 lines in -33.33 -36.33 133.33 130.33
          fill falloff 0.25 of 55.56, 4 lines in -44.44 37.04 66.67 148.15
          fill falloff 0.2 of 46.3, 4 lines in 46.3 -37.41 138.89 55.19
        layer 1.0 normal source-over
          fill solid 1.0, 3 lines in 0.0 0.0 100.0 100.0
          layer 1.0 normal source-over
            fill falloff 0.55 of 83.33, 4 lines in -33.33 -36.33 133.33 130.33
            fill falloff 0.25 of 55.56, 4 lines in -44.44 37.04 66.67 148.15
            fill falloff 0.2 of 46.3, 4 lines in 46.3 -37.41 138.89 55.19
          layer 1.0 normal destination-in, blur 12.0
            fill solid 1.0, 32 lines in -40.0 29.43 140.0 150.0
        """,
        .`begun line`: """
        ink
          fill solid 0.79, 159 lines in 0.05 28.37 127.14 50.73
          fill solid 0.82, 133 lines in -0.04 78.93 104.89 100.63
          fill solid 0.77, 19 lines in 111.67 78.8 126.72 83.36
          fill solid 0.89, 117 lines in 0.0 129.54 91.8 150.46
          fill solid 0.8, 35 lines in 98.31 129.19 126.7 133.36
          fill solid 0.87, 159 lines in -0.11 178.28 127.26 200.36
          fill solid 0.9, 63 lines in -0.2 238.36 42.91 250.22
          fill solid 0.77, 89 lines in 50.01 228.66 126.47 237.38
          fill solid 0.84, 159 lines in 0.01 278.86 126.47 300.73
        """,
        .vignette: """
        layer 1.0 normal destination-in, blur 7.0, displacement 7.0
          fill solid 1.0, 36 lines in 9.2 10.65 77.91 65.94
        layer 1.0 normal destination-in, blur 3.0, displacement 7.0
          fill solid 1.0, 65 lines in -7.09 10.02 111.21 100.08
        layer 0.4 normal source-over
          layer 1.0 normal source-over, blur 3.0, displacement 7.0
            fill solid 1.0, 36 lines in 9.2 10.65 77.91 65.94
          layer 1.0 normal destination-out, blur 5.0, displacement 7.0
            fill solid 1.0, 35 lines in 39.16 36.57 73.76 54.29
        layer 0.75 normal source-over
          layer 1.0 normal source-over, blur 3.0, displacement 7.0
            fill solid 1.0, 36 lines in 9.2 10.65 77.91 65.94
          layer 1.0 normal destination-out, blur 1.3, displacement 7.0
            fill solid 1.0, 35 lines in 24.47 10.44 75.85 60.1
        """,
        .group: """
        ink
          image, 4 lines in -2.08 7.76 11.08 22.83
            fill solid 0.82, 11 lines in -0.05 9.76 9.02 11.22
            fill solid 0.88, 11 lines in -0.08 18.39 9.08 20.83
          image, 4 lines in -2.11 47.76 11.06 62.36
            fill solid 0.8, 11 lines in -0.07 49.76 9.06 51.17
            fill solid 0.81, 11 lines in -0.11 58.76 9.03 60.36
          image, 4 lines in -2.06 77.32 11.06 92.74
            fill solid 0.9, 11 lines in -0.06 79.32 9.01 81.06
            fill solid 0.8, 11 lines in -0.03 88.98 9.06 90.74
        """,
        .faded: """
        ink
          image, 4 lines in -2.08 7.76 11.08 22.83
            fill solid 0.82, 11 lines in -0.05 9.76 9.02 11.22
            fill solid 0.88, 11 lines in -0.08 18.39 9.08 20.83
          layer 0.5 normal source-over
            image, 4 lines in -2.11 47.76 11.06 62.36
              fill solid 0.8, 11 lines in -0.07 49.76 9.06 51.17
              fill solid 0.81, 11 lines in -0.11 58.76 9.03 60.36
          image, 4 lines in -2.06 77.32 11.06 92.74
            fill solid 0.9, 11 lines in -0.06 79.32 9.01 81.06
            fill solid 0.8, 11 lines in -0.03 88.98 9.06 90.74
        """,
        .picture: """
        layer 1.0 normal source-over, grain 0.04 1.3, grain 0.02 4.5, grain 0.01 17.0
          image, 4 lines in 0.0 0.0 100.0 100.0
            fill solid 1.0, 3 lines in 0.0 0.0 100.0 100.0
            layer 1.0 normal source-over
              fill falloff 0.55 of 83.33, 4 lines in -33.33 -36.33 133.33 130.33
              fill falloff 0.25 of 55.56, 4 lines in -44.44 37.04 66.67 148.15
              fill falloff 0.2 of 46.3, 4 lines in 46.3 -37.41 138.89 55.19
          layer 1.0 multiply source-over, grain 0.09 1.3, grain 0.07 4.5, grain 0.02 17.0
            fill falloff 1.0 of 1.0, 4 lines in 19.0 19.0 21.0 21.0
            layer 1.0 normal destination-out
              layer 0.5 normal source-over, blur 2.0
                fill solid 1.0, 3 lines in 20.0 20.0 60.0 60.0
            layer 1.0 normal destination-in
              image, 4 lines in -25.0 -25.0 125.0 125.0
                layer 1.0 normal source-over, blur 3.0, displacement 7.0
                  fill solid 1.0, 36 lines in 9.2 10.65 77.91 65.94
          layer 1.0 multiply source-over
            fill falloff 1.0 of 1.0, 4 lines in 19.0 19.0 21.0 21.0
            layer 1.0 normal destination-out
              layer 0.5 normal source-over, blur 2.0
                fill solid 1.0, 3 lines in 20.0 20.0 60.0 60.0
            layer 1.0 normal destination-in
              image, 4 lines in -25.0 -25.0 125.0 125.0
                layer 0.4 normal source-over
                  layer 1.0 normal source-over, blur 3.0, displacement 7.0
                    fill solid 1.0, 36 lines in 9.2 10.65 77.91 65.94
                  layer 1.0 normal destination-out, blur 5.0, displacement 7.0
                    fill solid 1.0, 35 lines in 39.16 36.57 73.76 54.29
                layer 0.75 normal source-over
                  layer 1.0 normal source-over, blur 3.0, displacement 7.0
                    fill solid 1.0, 36 lines in 9.2 10.65 77.91 65.94
                  layer 1.0 normal destination-out, blur 1.3, displacement 7.0
                    fill solid 1.0, 35 lines in 24.47 10.44 75.85 60.1
          layer 1.0 normal source-over
            layer 1.0 normal destination-in
              image, 4 lines in -25.0 -25.0 125.0 125.0
                layer 1.0 normal source-over, blur 7.0, displacement 7.0
                  fill solid 1.0, 36 lines in 9.2 10.65 77.91 65.94
          layer 1.0 multiply source-over, grain 0.09 1.3, grain 0.07 4.5, grain 0.02 17.0
            layer 1.0 normal destination-in
              image, 4 lines in -25.0 -25.0 125.0 125.0
                layer 1.0 normal source-over, blur 8.0, displacement 7.0
                  fill solid 1.0, 37 lines in 2.19 14.82 81.47 66.91
          layer 1.0 normal source-over, blur 0.7
            layer 1.0 normal destination-in
              image, 4 lines in -25.0 -25.0 125.0 125.0
                layer 1.0 normal source-over, blur 6.0, displacement 7.0
                  fill solid 1.0, 36 lines in 9.2 10.65 77.91 65.94
          layer 0.75 multiply source-over, blur 0.55
            layer 1.0 normal destination-in
              image, 4 lines in -25.0 -25.0 125.0 125.0
                layer 1.0 normal source-over, blur 6.0, displacement 7.0
                  fill solid 1.0, 36 lines in 9.2 10.65 77.91 65.94
          layer 1.0 multiply source-over, blur 0.35, grain 0.25 1.2
            image, 4 lines in -2.08 47.76 11.08 62.83
              fill solid 0.82, 11 lines in -0.05 49.76 9.02 51.22
              fill solid 0.88, 11 lines in -0.08 58.39 9.08 60.83
            layer 1.0 normal destination-in
              image, 4 lines in -25.0 -25.0 125.0 125.0
                layer 1.0 normal source-over, blur 6.0, displacement 7.0
                  fill solid 1.0, 36 lines in 9.2 10.65 77.91 65.94
        """,
        .placed: """
        ink
          image, 4 lines in -2.08 7.76 11.08 22.83
            fill solid 0.82, 11 lines in -0.05 9.76 9.02 11.22
            fill solid 0.88, 11 lines in -0.08 18.39 9.08 20.83
          group 1.0 0.0 1.0 0.0 1.0 2.0
            image, 4 lines in -2.11 47.76 11.06 62.36
              fill solid 0.8, 11 lines in -0.07 49.76 9.06 51.17
              fill solid 0.81, 11 lines in -0.11 58.76 9.03 60.36
          image, 4 lines in -2.06 77.32 11.06 92.74
            fill solid 0.9, 11 lines in -0.06 79.32 9.01 81.06
            fill solid 0.8, 11 lines in -0.03 88.98 9.06 90.74
        """,
        .path: """
        back
          layer 1.0 multiply source-over, displacement 1.8
            layer 1.0 normal source-over, grain 0.12 2.5, grain 0.08 8.0, blur 0.6
              fill solid 0.51, 107 lines in -1.87 21.18 200.96 59.05
              fill solid 0.15, 107 lines in 5.41 22.72 192.17 59.35
              stroke 1.6 solid 0.3, 107 lines in 5.41 22.72 192.17 59.35
              fill falloff 0.19 of 35.61, 4 lines in 84.24 19.95 155.46 91.17
              fill falloff 0.24 of 69.25, 4 lines in 106.52 -10.69 245.02 127.8
              fill falloff 0.24 of 40.65, 4 lines in 19.01 0.91 100.3 82.2
              fill falloff 0.11 of 77.58, 4 lines in 7.5 -18.57 162.66 136.59
              fill falloff 0.24 of 47.82, 4 lines in 43.44 -7.65 139.08 87.99
              fill falloff 0.12 of 78.46, 4 lines in 101.36 -30.42 258.28 126.5
              stroke 7.0 solid 0.48, 107 lines in -1.87 21.18 200.96 59.05
              stroke 2.6 solid 0.95, 107 lines in -1.87 21.18 200.96 59.05
              layer 1.0 normal destination-in
                fill solid 1.0, 107 lines in -1.87 21.18 200.96 59.05
          layer 1.0 multiply source-over, displacement 1.8
            layer 1.0 normal source-over, grain 0.12 2.5, grain 0.08 8.0, blur 0.6
              fill solid 0.24, 37 lines in 120.24 27.74 182.5 46.51
              fill solid 0.07, 37 lines in 121.07 25.74 180.54 47.12
              stroke 1.6 solid 0.08, 37 lines in 121.07 25.74 180.54 47.12
              fill falloff 0.12 of 18.75, 4 lines in 103.21 25.4 140.72 62.91
              stroke 7.0 solid 0.13, 37 lines in 120.24 27.74 182.5 46.51
              stroke 2.6 solid 0.26, 37 lines in 120.24 27.74 182.5 46.51
              layer 1.0 normal destination-in
                fill solid 1.0, 37 lines in 120.24 27.74 182.5 46.51
          layer 1.0 multiply source-over, displacement 1.8
            layer 1.0 normal source-over, grain 0.12 2.5, grain 0.08 8.0, blur 0.6
              fill solid 0.22, 43 lines in 23.84 26.75 96.29 44.31
              fill solid 0.07, 43 lines in 30.62 24.05 94.75 44.84
              stroke 1.6 solid 0.08, 43 lines in 30.62 24.05 94.75 44.84
              fill falloff 0.1 of 19.52, 4 lines in 70.99 19.21 110.04 58.25
              stroke 7.0 solid 0.12, 43 lines in 23.84 26.75 96.29 44.31
              stroke 2.6 solid 0.24, 43 lines in 23.84 26.75 96.29 44.31
              layer 1.0 normal destination-in
                fill solid 1.0, 43 lines in 23.84 26.75 96.29 44.31
          layer 1.0 multiply source-over, displacement 1.8
            layer 1.0 normal source-over, grain 0.12 2.5, grain 0.08 8.0, blur 0.6
              fill solid 0.3, 35 lines in 73.07 29.82 135.28 40.02
              fill solid 0.09, 35 lines in 73.77 27.04 131.24 41.49
              stroke 1.6 solid 0.11, 35 lines in 73.77 27.04 131.24 41.49
              fill falloff 0.12 of 15.43, 4 lines in 103.53 17.79 134.39 48.65
              stroke 7.0 solid 0.17, 35 lines in 73.07 29.82 135.28 40.02
              stroke 2.6 solid 0.33, 35 lines in 73.07 29.82 135.28 40.02
              layer 1.0 normal destination-in
                fill solid 1.0, 35 lines in 73.07 29.82 135.28 40.02
        ink
          fill solid 0.8, 241 lines in 0.83 36.7 193.37 58.07
          fill solid 0.9, 61 lines in -1.09 30.72 48.08 46.07
          fill solid 0.83, 175 lines in 54.53 20.78 197.77 39.47
        faint
          fill solid 0.54, 67 lines in 54.46 39.25 107.32 44.71
          fill solid 0.54, 21 lines in 20.99 32.15 37.77 37.59
        """,
        .reused: """
        ink
          image, 4 lines in -2.08 7.76 11.08 22.83
            fill solid 0.82, 11 lines in -0.05 9.76 9.02 11.22
            fill solid 0.88, 11 lines in -0.08 18.39 9.08 20.83
          image, 4 lines in -2.11 47.76 11.06 62.36
            fill solid 0.8, 11 lines in -0.07 49.76 9.06 51.17
            fill solid 0.81, 11 lines in -0.11 58.76 9.03 60.36
          image, 4 lines in -2.06 77.32 11.06 92.74
            fill solid 0.9, 11 lines in -0.06 79.32 9.01 81.06
            fill solid 0.8, 11 lines in -0.03 88.98 9.06 90.74
        """,
        .single: """
        ink
          group 1.0 0.0 0.0 0.0 1.0 0.0
            fill solid 0.82, 11 lines in -0.05 9.76 9.02 11.22
        """,
        .nested: """
        ink
          image, 4 lines in -2.08 7.76 11.08 22.83
            fill solid 0.82, 11 lines in -0.05 9.76 9.02 11.22
            fill solid 0.88, 11 lines in -0.08 18.39 9.08 20.83
          group 1.0 0.0 1.0 0.0 1.0 2.0
            image, 4 lines in -2.11 47.76 11.06 62.36
              fill solid 0.8, 11 lines in -0.07 49.76 9.06 51.17
              fill solid 0.81, 11 lines in -0.11 58.76 9.03 60.36
          image, 4 lines in -2.06 77.32 11.06 92.74
            fill solid 0.9, 11 lines in -0.06 79.32 9.01 81.06
            fill solid 0.8, 11 lines in -0.03 88.98 9.06 90.74
        """,
        .interrupted: """
        ink
          image, 4 lines in -2.08 7.76 11.08 22.83
            fill solid 0.82, 11 lines in -0.05 9.76 9.02 11.22
            fill solid 0.88, 11 lines in -0.08 18.39 9.08 20.83
          fill falloff 1.0 of 1.0, 4 lines in 19.0 19.0 21.0 21.0
          image, 4 lines in -2.11 77.76 11.06 92.36
            fill solid 0.8, 11 lines in -0.07 79.76 9.06 81.17
            fill solid 0.81, 11 lines in -0.11 88.76 9.03 90.36
        """,
        .lasting: """
        back
          layer 1.0 normal destination-out
            fill solid 1.0, 3 lines in 20.0 20.0 60.0 60.0
          layer 0.5 normal destination-out
            group 1.0 0.0 0.0 0.0 1.0 0.0
              fill solid 1.0, 3 lines in 20.0 20.0 60.0 60.0
          layer 0.5 normal source-over
            group 1.0 0.0 0.0 0.0 1.0 0.0
              layer 1.0 normal destination-out
                fill solid 1.0, 3 lines in 20.0 20.0 60.0 60.0
        front
          layer 1.0 normal destination-out
            fill solid 1.0, 3 lines in 20.0 20.0 60.0 60.0
          layer 0.5 normal destination-out
            group 1.0 0.0 0.0 0.0 1.0 0.0
              fill solid 1.0, 3 lines in 20.0 20.0 60.0 60.0
          layer 0.5 normal source-over
            group 1.0 0.0 0.0 0.0 1.0 0.0
              layer 1.0 normal destination-out
                fill solid 1.0, 3 lines in 20.0 20.0 60.0 60.0
        lights
          layer 1.0 normal destination-out
            fill solid 1.0, 3 lines in 20.0 20.0 60.0 60.0
          layer 0.5 normal destination-out
            group 1.0 0.0 0.0 0.0 1.0 0.0
              fill solid 1.0, 3 lines in 20.0 20.0 60.0 60.0
          layer 0.5 normal source-over
            group 1.0 0.0 0.0 0.0 1.0 0.0
              layer 1.0 normal destination-out
                fill solid 1.0, 3 lines in 20.0 20.0 60.0 60.0
        ink
          layer 1.0 normal destination-out
            fill solid 1.0, 3 lines in 20.0 20.0 60.0 60.0
          layer 0.5 normal destination-out
            group 1.0 0.0 0.0 0.0 1.0 0.0
              fill solid 1.0, 3 lines in 20.0 20.0 60.0 60.0
        faint
          layer 1.0 normal destination-out
            fill solid 1.0, 3 lines in 20.0 20.0 60.0 60.0
          layer 0.5 normal destination-out
            group 1.0 0.0 0.0 0.0 1.0 0.0
              fill solid 1.0, 3 lines in 20.0 20.0 60.0 60.0
        cuts
          fill solid 1.0, 3 lines in 20.0 20.0 60.0 60.0
        lasting ink
          layer 0.5 normal source-over
            group 1.0 0.0 0.0 0.0 1.0 0.0
              fill solid 0.82, 11 lines in -0.05 9.76 9.02 11.22
              layer 1.0 normal destination-out
                fill solid 1.0, 3 lines in 20.0 20.0 60.0 60.0
        lasting faint
          layer 0.5 normal source-over
            group 1.0 0.0 0.0 0.0 1.0 0.0
              fill solid 0.88, 11 lines in -0.08 18.39 9.08 20.83
              layer 1.0 normal destination-out
                fill solid 1.0, 3 lines in 20.0 20.0 60.0 60.0
        """,
        .spreading: """
        layer 1.0 multiply source-over
          fill falloff 1.0 of 1.0, 4 lines in 19.0 19.0 21.0 21.0
          layer 1.0 normal destination-in, blur 3.5, displacement 13.0
            fill solid 1.0, 95 lines in -6.73 1.25 83.28 79.48
        layer 0.6 multiply source-over
          fill falloff 1.0 of 1.0, 4 lines in 19.0 19.0 21.0 21.0
          layer 1.0 normal destination-in, blur 6.0, displacement 13.0
            layer 1.0 normal source-over
              stroke 22.0 solid 1.0, 95 lines in -6.39 1.61 82.94 79.12
        """,
        .`soaked light`: """
        layer 1.0 normal source-over
          fill falloff 1.0 of 1.0, 4 lines in 19.0 19.0 21.0 21.0
          layer 1.0 normal destination-in, blur 3.5, displacement 13.0
            fill solid 1.0, 95 lines in -24.68 -13.39 99.37 94.56
        layer 0.65 normal source-over
          fill falloff 1.0 of 1.0, 4 lines in 19.0 19.0 21.0 21.0
          layer 1.0 normal destination-out, blur 3.5, displacement 13.0
            fill solid 1.0, 95 lines in -24.68 -13.39 99.37 94.56
        """,
        .open: """
        layer 1.0 multiply source-over
          fill falloff 1.0 of 1.0, 4 lines in 19.0 19.0 21.0 21.0
          layer 1.0 normal destination-in, blur 3.5, displacement 13.0
            fill solid 1.0, 95 lines in -24.68 -13.39 99.37 94.56
        layer 0.65 multiply source-over
          fill falloff 1.0 of 1.0, 4 lines in 19.0 19.0 21.0 21.0
          layer 1.0 normal destination-out, blur 3.5, displacement 13.0
            fill solid 1.0, 95 lines in -24.68 -13.39 99.37 94.56
        layer 0.6 multiply source-over
          fill falloff 1.0 of 1.0, 4 lines in 19.0 19.0 21.0 21.0
          layer 1.0 normal destination-in, blur 6.0, displacement 13.0
            layer 1.0 normal source-over
              stroke 22.0 solid 0.13, 95 lines in -24.33 -13.04 99.03 94.2
        """,
        .draining: """
        layer 1.0 multiply source-over
          fill falloff 1.0 of 1.0, 4 lines in 19.0 19.0 21.0 21.0
          layer 1.0 normal destination-in, blur 3.5, displacement 13.0
            fill solid 1.0, 95 lines in -2.07 6.17 78.06 74.58
        layer 0.35 multiply source-over
          fill falloff 1.0 of 1.0, 4 lines in 19.0 19.0 21.0 21.0
          layer 1.0 normal destination-out, blur 3.5, displacement 13.0
            fill solid 1.0, 95 lines in -2.07 6.17 78.06 74.58
        layer 0.6 multiply source-over
          fill falloff 1.0 of 1.0, 4 lines in 19.0 19.0 21.0 21.0
          layer 1.0 normal destination-in, blur 6.0, displacement 13.0
            layer 1.0 normal source-over
              stroke 22.0 solid 1.0, 95 lines in -1.71 6.52 77.71 74.22
        """,
        .limb: """
        front
          layer 1.0 multiply source-over, displacement 1.8
            layer 1.0 normal source-over, grain 0.12 2.5, grain 0.08 8.0, blur 0.5
              fill solid 0.6, 137 lines in -12.7 26.91 212.07 53.15
              fill solid 0.18, 137 lines in -0.22 25.25 203.69 55.7
              stroke 1.6 solid 0.17, 137 lines in -0.22 25.25 203.69 55.7
              stroke 7.0 solid 0.26, 137 lines in -12.7 26.91 212.07 53.15
              stroke 2.6 solid 0.53, 137 lines in -12.7 26.91 212.07 53.15
              layer 1.0 normal destination-in
                fill solid 1.0, 137 lines in -12.7 26.91 212.07 53.15
        ink
          fill solid 0.84, 65 lines in -12.57 44.28 38.4 53.74
          fill solid 0.88, 477 lines in -12.46 26.38 213.53 53.77
        """,
    ]
}
