import QtQuick 2.15
import QtQuick.Window 2.15

Window {
    id: window
    width: 960
    height: 680
    visible: true
    title: qsTr("Microorganisms")

    Rectangle {
        anchors.fill: parent
        color: "#E4DCF7" // pastel lavender
    }

    Canvas {
        id: canvas
        anchors.fill: parent
        renderStrategy: Canvas.Cooperative

        property real t: 0

        // ---- organism definitions ----
        // Diatoms: slow-drifting, radially patterned, pulsing frustules.
        property var diatoms: [
            { x: 0.18, y: 0.28, r: 46, rot: 0.3,  speed: 0.15, phase: 0.0 },
            { x: 0.64, y: 0.16, r: 32, rot: -0.6, speed: 0.22, phase: 1.7 },
            { x: 0.82, y: 0.60, r: 50, rot: 1.1,  speed: 0.12, phase: 3.1 },
            { x: 0.30, y: 0.78, r: 36, rot: -0.2, speed: 0.18, phase: 4.4 }
        ]

        // Parameciums: actively "swimming" slipper-shaped bodies with
        // a metachronal (traveling) wave of beating cilia.
        property var parameciums: [
            { baseX: 0.50, baseY: 0.50, ampX: 230, ampY: 170, spX: 0.35, spY: 0.23, phX: 0.0, phY: 1.2, len: 58, wid: 23, phase: 0.6 },
            { baseX: 0.40, baseY: 0.60, ampX: 190, ampY: 210, spX: 0.27, spY: 0.31, phX: 2.1, phY: 0.4, len: 44, wid: 17, phase: 2.9 },
            { baseX: 0.62, baseY: 0.42, ampX: 260, ampY: 130, spX: 0.19, spY: 0.26, phX: 0.9, phY: 3.0, len: 68, wid: 25, phase: 5.2 }
        ]

        // Parametric body radius for a paramecium: a stretched ellipse
        // with the trailing end pinched narrower, plus a gentle traveling
        // ripple so the outline never sits perfectly still.
        function bodyRadius(angle, len, wid, time, phase) {
            var ellipse = 1 / Math.sqrt(Math.pow(Math.cos(angle) / len, 2) + Math.pow(Math.sin(angle) / wid, 2));
            var tailTaper = 1 - 0.3 * Math.max(0, -Math.cos(angle));
            var wobble = 1 + 0.035 * Math.sin(angle * 5 + time * 2.4 + phase);
            return ellipse * tailTaper * wobble;
        }

        function drawDiatom(ctx, d) {
            ctx.save();
            var cx = d.x * width + 18 * Math.sin(t * d.speed * 0.5 + d.phase);
            var cy = d.y * height + 14 * Math.cos(t * d.speed * 0.4 + d.phase * 1.3);
            ctx.translate(cx, cy);
            ctx.rotate(d.rot + t * 0.03 * ((d.phase % 2 < 1) ? 1 : -1));

            var pulse = 1 + 0.04 * Math.sin(t * 0.8 + d.phase);
            var rx = d.r * pulse;
            var ry = d.r * 0.55 * pulse;

            ctx.strokeStyle = "white";
            ctx.lineWidth = 1.4;

            // outer frustule outline
            ctx.beginPath();
            ctx.ellipse(-rx, -ry, rx * 2, ry * 2);
            ctx.stroke();

            // central raphe line
            ctx.beginPath();
            ctx.moveTo(-rx * 0.85, 0);
            ctx.lineTo(rx * 0.85, 0);
            ctx.stroke();

            // radiating striae
            var n = 20;
            for (var i = 0; i < n; i++) {
                var a = (i / n) * Math.PI * 2;
                var ex = Math.cos(a) * rx;
                var ey = Math.sin(a) * ry;
                var ix = Math.cos(a) * rx * 0.35;
                var iy = Math.sin(a) * ry * 0.35;
                ctx.beginPath();
                ctx.moveTo(ix, iy);
                ctx.lineTo(ex, ey);
                ctx.stroke();
            }

            // inner ring of areolae (pores), slowly rotating
            var dotsN = 14;
            for (var j = 0; j < dotsN; j++) {
                var da = (j / dotsN) * Math.PI * 2 + t * 0.1;
                var dx = Math.cos(da) * rx * 0.6;
                var dy = Math.sin(da) * ry * 0.6;
                ctx.beginPath();
                ctx.arc(dx, dy, 1.1, 0, Math.PI * 2);
                ctx.stroke();
            }

            ctx.restore();
        }

        function drawParamecium(ctx, p) {
            var time = t;
            // position + heading derived from a smooth wandering path,
            // so the body visibly orients toward its direction of travel
            var vx = p.ampX * p.spX * Math.cos(time * p.spX + p.phX);
            var vy = p.ampY * p.spY * Math.cos(time * p.spY + p.phY);
            var cx = p.baseX * width + p.ampX * Math.sin(time * p.spX + p.phX);
            var cy = p.baseY * height + p.ampY * Math.sin(time * p.spY + p.phY);
            var heading = Math.atan2(vy, vx);

            ctx.save();
            ctx.translate(cx, cy);
            ctx.rotate(heading);

            ctx.strokeStyle = "white";
            ctx.lineWidth = 1.3;

            // body outline
            var steps = 48;
            ctx.beginPath();
            for (var i = 0; i <= steps; i++) {
                var a = (i / steps) * Math.PI * 2;
                var r = bodyRadius(a, p.len, p.wid, time, p.phase);
                var px = Math.cos(a) * r;
                var py = Math.sin(a) * r;
                if (i === 0) ctx.moveTo(px, py);
                else ctx.lineTo(px, py);
            }
            ctx.closePath();
            ctx.stroke();

            // oral groove near the front
            ctx.beginPath();
            ctx.moveTo(p.len * 0.55, -p.wid * 0.12);
            ctx.quadraticCurveTo(p.len * 0.25, 0, p.len * 0.5, p.wid * 0.22);
            ctx.stroke();

            // cilia: a traveling (metachronal) wave around the perimeter
            var ciliaN = 40;
            for (var c = 0; c < ciliaN; c++) {
                var ca = (c / ciliaN) * Math.PI * 2;
                var cr = bodyRadius(ca, p.len, p.wid, time, p.phase);
                var bx = Math.cos(ca) * cr;
                var by = Math.sin(ca) * cr;
                var beat = Math.sin(time * 7 - c * 0.5) * 0.35;
                var outAngle = ca + beat;
                var clen = 5 + 2 * Math.max(0, Math.sin(beat * 2));
                var tx = bx + Math.cos(outAngle) * clen;
                var ty = by + Math.sin(outAngle) * clen;
                ctx.beginPath();
                ctx.moveTo(bx, by);
                ctx.lineTo(tx, ty);
                ctx.stroke();
            }

            ctx.restore();
        }

        onPaint: {
            var ctx = getContext("2d");
            ctx.reset();
            ctx.clearRect(0, 0, width, height);

            for (var i = 0; i < diatoms.length; i++)
                drawDiatom(ctx, diatoms[i]);

            for (var j = 0; j < parameciums.length; j++)
                drawParamecium(ctx, parameciums[j]);
        }

        Timer {
            interval: 16
            running: true
            repeat: true
            onTriggered: {
                canvas.t += 0.016;
                canvas.requestPaint();
            }
        }
    }
}
