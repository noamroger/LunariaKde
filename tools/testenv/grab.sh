#!/bin/bash
# In the container: grab.sh FILE, a picture of the whole screen.
DISPLAY=$SCREEN import -window root "$1"
