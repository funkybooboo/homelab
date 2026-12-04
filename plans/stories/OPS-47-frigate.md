# OPS-47: frigate -- the NVR

As the operator, I want frigate watching the household cameras, so that recordings and object detection run on our hardware instead of a vendor's cloud.

**Status**: planned, blocked (the dependency is the cameras; the prerequisite machinery is GPU passthrough -- the media node's GTX 1060 or a future card; from the retired services backlog, 2026-12-04)

## Acceptance criteria

- [ ] A declared guest (manifest + role) with the GPU passthrough proven
- [ ] Camera feeds recorded; object detection running on the GPU
- [ ] Storage on the media tree; retention configured
- [ ] Alerts ride the campfire channel, bad-news-only
