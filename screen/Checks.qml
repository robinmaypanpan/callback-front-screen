import QtQuick 2.6

// The desktop's gray, as a checkerboard: the panel can't show an even gray.
Canvas {
    antialiasing: false
    smooth: false
    onPaint: {
        var ctx = getContext("2d")
        ctx.reset()
        ctx.fillStyle = "white"
        ctx.fillRect(0, 0, width, height)
        ctx.fillStyle = "black"
        for (var y = 0; y < height; ++y)
            for (var x = y % 2; x < width; x += 2) ctx.fillRect(x, y, 1, 1)
    }
}
