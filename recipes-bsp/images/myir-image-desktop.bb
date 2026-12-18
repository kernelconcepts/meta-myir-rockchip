require myir-image.inc

SUMMARY = "Weston desktop image for MYIR MYD-YR3506"

# Enable `DISTRO_FEATURES += "wayland opengl"` in build/conf/local.conf (or use
# a Wayland-enabled distro config) for building this image.

IMAGE_INSTALL += " \
    weston \
    weston-init \
    alsa-utils \
    gstreamer1.0 \
    gstreamer1.0-plugins-base \
"
