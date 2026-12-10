ARCHS = arm64
TARGET = iphone:clang:latest:11.0
INSTALL_TARGET_PROCESSES = subwaysurfers

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = UnityFullScreenZoom
UnityFullScreenZoom_FILES = UnityFullScreenZoom.m
UnityFullScreenZoom_FRAMEWORKS = UIKit CoreGraphics
UnityFullScreenZoom_CFLAGS = -fobjc-arc
UnityFullScreenZoom_LDFLAGS = -lsubstrate

include $(THEOS_MAKE_PATH)/tweak.mk
