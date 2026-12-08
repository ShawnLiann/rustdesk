import CoreVideo
import CoreGraphics
import Foundation

final class Counter { var n = 0 }

let display = CGMainDisplayID()
print("display=\(display) bounds=\(CGDisplayBounds(display))")
let counter = Counter()
let sem = DispatchSemaphore(value: 0)

guard let stream = CGDisplayStream(dispatchQueueDisplay: display, outputWidth: 320, outputHeight: 180, pixelFormat: Int32(kCVPixelFormatType_32BGRA), properties: nil, queue: DispatchQueue(label: "probe"), handler: { status, _, _, _ in
    counter.n += 1
    if counter.n >= 3 { sem.signal() }
}) else {
    print("cgdisplaystream=create_failed")
    exit(2)
}

if stream.start().rawValue != 0 {
    print("cgdisplaystream=start_failed")
    exit(3)
}
_ = sem.wait(timeout: .now() + 8)
stream.stop()
print("cgdisplaystream_frames=\(counter.n)")
