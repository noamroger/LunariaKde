"""The monochrome icons of the Lunaria icon theme: which glyph answers to which
icon name. tools/icons.py writes them.

The glyphs come from Phosphor Icons (MIT, https://phosphoricons.com), copied
to tools/icon-src/phosphor.json: thick rounded lines for actions, solid shapes
for things, like the symbols of LunariaOS. To use a glyph that is not in that
file yet, add it here, then run tools/icon-src/update.py.

Table format: one glyph per line, then the icon names it answers to. The weight
is the one of the table (bold = lines, fill = solid); "glyph.fill" or
"glyph.bold" changes it for one line. "+colour" uses a semantic colour of the
colour scheme: negative, neutral, positive or highlight.

No short generic names ("code", "note", "window"): KDE shortens a missing icon
name at each dash, so "code" would also answer for "code-oss".
"""
import json
import math
import os

SRC = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "icon-src", "phosphor.json")

# ------------------------------------------------- actions, every size (lines)
ACTIONS = """
plus                list-add gtk-add entry-new contact-new-plus value-increase zoom-in-map add-subtitle
minus               list-remove gtk-remove value-decrease
x                   window-close dialog-close gtk-close tab-close edit-delete-remove entry-delete view-close
x                   edit-none
prohibit            dialog-cancel process-stop gtk-stop gtk-cancel gtk-no action-unavailable emblem-unavailable paint-none
check               dialog-ok dialog-ok-apply gtk-ok gtk-apply gtk-yes object-select checkmark approved answer-correct emblem-ok emblem-default
checks              mail-mark-read edit-select-all-done
trash               edit-delete gtk-delete edit-delete-shred trash-empty layer-delete albumfolder-delete edit-table-delete-row edit-table-delete-column
broom               edit-clear-history edit-clear-all gtk-clear run-build-clean clean-up
backspace           edit-clear edit-clear-locationbar-ltr
x-circle.fill       edit-clear-locationbar-rtl
copy                edit-copy gtk-copy edit-duplicate tab-duplicate window-duplicate layer-duplicate document-multiple view-pages-facing-first-centered
path                edit-copy-path edit-path
clipboard-text      edit-paste gtk-paste edit-paste-style edit-paste-in-place
scissors            edit-cut gtk-cut
arrow-u-up-left     edit-undo gtk-undo document-revert edit-undo-history
arrow-u-up-right    edit-redo gtk-redo
arrow-counter-clockwise edit-reset object-rotate-left transform-rotate-left start-over view-restore-default restoration
arrow-clockwise     object-rotate-right transform-rotate transform-rotate-right system-reboot system-restart system-reboot-update
arrows-clockwise    view-refresh gtk-refresh folder-sync emblem-synchronizing state-sync mail-receive mail-send-receive dirsync view-update-none exchange-positions document-replace
floppy-disk         document-save gtk-save gtk-floppy media-floppy system-save-session
floppy-disk-back    document-save-as gtk-save-as document-save-as-template
files               document-save-all edit-copy-all document-open-recent-multiple
file-plus           document-new gtk-new document-new-from-template project-development-new-template entry-create
folder-open         document-open gtk-open document-open-folder project-open folder-open-recent quickopen quickopen-file document-open-data
clock-counter-clockwise document-open-recent view-history gtk-revert-to-saved document-revert-to-version media-playback-start-recent
cloud               document-open-remote
note-pencil         document-edit entry-edit edit-entry open-for-editing document-annotate annotations
pencil-simple       edit-rename gtk-edit draw-freehand edit-line-width document-edit-sign edit-image editor-edit
pencil-line         edit-symbol draw-path
info                document-properties gtk-properties help-about gtk-about documentinfo dialog-object-properties view-pim-notes-info showinfo kt-info-widget
export              document-export document-share upload-media document-export-table folder-upload send-to
download-simple     document-import browser-download folder-download-action vcs-pull cloud-download run-install albumfolder-importdir
arrow-circle-down   get-hot-new-stuff update-download system-upgrade
upload-simple       vcs-push cloud-upload
paper-plane-tilt    document-send mail-send mail-sent mail-send-action mail-message-new-send
printer             document-print document-print-direct gtk-print
eye                 view-preview document-preview document-print-preview view-visible password-show-on gtk-print-preview layer-visible-on view-pim-preview dialog-icon-preview document-preview-archive
eye-slash           view-hidden password-show-off layer-visible-off view-private-hidden
x-square            document-close project-development-close-all
magnifying-glass    edit-find system-search gtk-find folder-saved-search view-pim-search
list-magnifying-glass edit-find-replace gtk-find-and-replace search-replace
arrow-line-down     go-down-search go-bottom gtk-goto-bottom
arrow-line-up       go-up-search go-top gtk-goto-top
magnifying-glass-plus  zoom-in gtk-zoom-in page-zoom
magnifying-glass-minus zoom-out gtk-zoom-out
frame-corners       zoom-original gtk-zoom-100 zoom-1-to-1
corners-out         zoom-fit-best gtk-zoom-fit zoom-fit-page zoom-fit-selection view_fit_to_page zoom-select-fit
arrows-horizontal   zoom-fit-width panel-fit-width resizecol distribute-horizontal distribute-horizontal-x distribute-horizontal-gaps
arrows-vertical     zoom-fit-height panel-fit-height resizerow distribute-vertical distribute-vertical-y
arrows-out          view-fullscreen gtk-fullscreen transform-scale
arrows-in           view-restore gtk-leave-fullscreen window-restore-size view-fullscreen-exit
arrows-out-cardinal transform-move edit-move transform-browse
gear                configure settings-configure gtk-preferences system-configure games-config-options run-build-configure emblem-system
sliders-horizontal  configure-toolbars preferences-other-sliders adjustlevels games-config-custom
keyboard            configure-shortcuts input-keyboard-action
wrench              games-solve-tools run-build-prune
magic-wand          tools-wizard tools-media-optical-format quickwizard redeyes autocorrection enhance
bug                 tools-report-bug debug-run-bug
text-aa             tools-check-spelling text-wrap-aa dialog-text-and-font font-size-aa
question            help help-contents help-contextual help-hint help-whatsthis gtk-help help-faq help-keybord-shortcuts system-help
heart               help-donate donate love emblem-favorite-heart
sign-out            application-exit gtk-quit system-log-out
power               system-shutdown system-shutdown-update
moon                system-suspend
snowflake           system-hibernate system-suspend-hibernate
lock-simple         system-lock-screen object-locked emblem-locked emblem-readonly emblem-encrypted-locked changes-prevent mail-encrypted document-encrypt encrypted-locked
lock-simple-open    object-unlocked emblem-unlocked emblem-encrypted-unlocked changes-allow mail-decrypt document-decrypt
user-switch         system-switch-user user-others-switch
play.fill           media-playback-start gtk-media-play media-play media-playback-playing player_play debug-run chronometer-start media-playlist-play run-build
pause.fill          media-playback-pause gtk-media-pause media-playback-paused emblem-pause chronometer-pause media-playback-suspend
stop.fill           media-playback-stop gtk-media-stop media-playback-stopped
record.fill         media-record gtk-media-record
skip-forward.fill   media-skip-forward gtk-media-next media-playlist-append-next
skip-back.fill      media-skip-backward gtk-media-previous
fast-forward.fill   media-seek-forward gtk-media-forward
rewind.fill         media-seek-backward gtk-media-rewind
eject.fill          media-eject
repeat              media-playlist-repeat media-repeat-all media-playlist-repeat-playlist
repeat-once         media-playlist-repeat-song media-repeat-single
arrow-right         media-playlist-normal media-repeat-none
shuffle             media-playlist-shuffle media-random-tracks media-random-albums-amarok randomize
list-plus           media-playlist-append
music-notes         emblem-music media-album-track view-media-track view-media-playlist media-track-show-active
microphone-stage    view-media-artist view-media-lyrics
vinyl-record        media-default-album media-album-cover view-media-album-cover
terminal            gtk-execute run-build-file dialog-scripts
caret-left          go-previous gtk-go-back arrow-left-small pan-start go-previous-view go-previous-view-page draw-arrow-back go-previous-use
caret-right         go-next gtk-go-forward pan-end go-next-view go-next-view-page go-next-use
caret-up            go-up gtk-go-up pan-up arrow-up
caret-down          go-down gtk-go-down pan-down arrow-down
caret-left          arrow-left
caret-right         arrow-right
caret-double-left   arrow-left-double go-first gtk-goto-first go-first-view go-first-view-page
caret-double-right  arrow-right-double go-last gtk-goto-last go-last-view go-last-view-page
caret-double-up     arrow-up-double
caret-double-down   arrow-down-double
arrow-elbow-down-right go-jump go-jump-definition go-jump-declaration debug-step-into
arrow-bend-down-right debug-step-over
arrow-elbow-right-up debug-step-out
house               go-home gtk-home
arrow-square-out    open-link document-open-external link-external insert-link-external
link                insert-link edit-link gtk-link
link-break          remove-link edit-link-broken
dots-three-circle   overflow-menu application-menu-overflow
dots-three          view-more view-more-horizontal overflow-menu-left overflow-menu-right
list                application-menu open-menu show-menu gtk-index menu_new
squares-four        view-list-icons view-grid view-choose view-group view-app-grid object-rows view-pages-overview
list-dashes         view-list-details view-list format-list-unordered
list-bullets        view-list-text view-list-compact
tree-view           view-list-tree view-sidetree view-list-tree-map
list-numbers        format-list-ordered
funnel              view-filter gtk-filter view-filter-action
sort-ascending      view-sort-ascending gtk-sort-ascending sort-name
sort-descending     view-sort view-sort-descending gtk-sort-descending handle-sort
columns             view-split-left-right view-dual view-file-columns view-column view-pages-facing
rows                view-split-top-bottom view-split-effect
layout              dashboard-show view-presentation-layout plasma-dashboard
sidebar-simple      sidebar-expand-left sidebar-collapse-left sidebar-show view-sidebar sidebar-collapse view-left-new view-left-close
sidebar-simple>     sidebar-expand-right sidebar-collapse-right sidebar-show-right view-right-new view-right-close
swap                swap-panels document-swap kr_swap
eye-slash           view-private edit-hide
qr-code             view-barcode-qr view-barcode
plus-square         tab-new window-new gtk-window-new folder-add-tab
x-square            tab-close-other
arrow-square-out    tab-detach
push-pin            window-pin emblem-pinned
push-pin-slash      window-unpin
minus               window-minimize
square              window-maximize
copy-simple         window-restore
arrow-fat-line-up   window-keep-above
arrow-fat-line-down window-keep-below
caret-line-up       window-shade collapse-all
caret-line-down     window-unshade expand-all
monitor             virtual-desktops
circles-three-plus  activities
folder-plus         folder-new folder-add
user-plus           contact-new list-add-user user-group-new
address-book        address-book-new view-pim-contacts addressbook-details
bookmark-simple     bookmark-new bookmarks bookmarks-bookmarklet gtk-bookmark bookmark-add-folder
bookmarks-simple    bookmarks-organize bookmark-toolbar
bookmark-simple.fill bookmark-remove bookmark-edit
star                favorite non-starred rating-unrated bookmark-star view-media-favorite
star.fill           starred rating emblem-favorite games-highscores
star-half.fill      semi-starred rating-half
flag                flag-black
flag.fill+negative  flag-red mail-mark-important
flag.fill+neutral   flag-yellow
flag.fill+positive  flag-green
flag.fill+highlight flag-blue
tag                 tag tag-new mail-tagged tag-edit tag-assigned
tag-simple          tag-delete tag-remove
paperclip           mail-attachment document-attach
envelope-simple     mail-message-new mail-message mail-mark-unread mail-unread mail-unread-new view-pim-mail
envelope-simple-open mail-read mail-mark-notjunk mail-replied-read
warning-octagon     mail-mark-junk
arrow-bend-up-left  mail-reply-sender mail-replied mail-reply
arrow-bend-double-up-left mail-reply-all mail-reply-list
arrow-bend-up-right mail-forward mail-forwarded
seal-check          mail-signed mail-signed-verified view-certificate
chat-text           edit-comment dialog-messages message-new irc-voice im-user-comment
chat-centered-text  insert-text-frame note-callout
smiley              smiley insert-emoticon stickers face-smile preferences-desktop-emoticons-action
image               insert-image view-preview-image document-image image-insert viewimage
text-t              insert-text draw-text edittext tool-text edit-select-text insert-text-frame-t typewriter
minus-square        insert-horizontal-rule
table               insert-table edit-table view-form-table
rows-plus-bottom    edit-table-insert-row-under edit-table-insert-row-below edit-table-insert-row-above
columns-plus-right  edit-table-insert-column-right edit-table-insert-column-left
text-b              format-text-bold gtk-bold
text-italic         format-text-italic gtk-italic
text-underline      format-text-underline gtk-underline format-text-underline-squiggle
text-strikethrough  format-text-strikethrough gtk-strikethrough
text-superscript    format-text-superscript
text-subscript      format-text-subscript
text-align-left     format-justify-left gtk-justify-left format-text-direction-ltr align-horizontal-left-text
text-align-right    format-justify-right gtk-justify-right format-text-direction-rtl
text-align-center   format-justify-center gtk-justify-center
text-align-justify  format-justify-fill gtk-justify-fill text-wrap
text-indent         format-indent-more gtk-indent
text-outdent        format-indent-less gtk-unindent
text-aa             format-font-size-more format-font-size-less format-text-uppercase format-text-lowercase format-text-capitalize font-face gtk-select-font font-enable font-disable character-set languages text-aa-font
text-a-underline    format-text-color
paint-bucket        format-fill-color fill-color color-fill
palette             color-select color-management gtk-select-color paper-color colors-chromablue
eyedropper          color-picker gtk-color-picker
paint-brush         draw-brush
eraser              draw-eraser draw-eraser-delete-objects
highlighter         draw-highlight
line-segment        draw-line draw-polyline-line
line-segments       draw-polyline draw-polygon-line
arrow-up-right      draw-arrow
arrow-right         draw-arrow-forward
arrow-up            draw-arrow-up
arrow-down          draw-arrow-down
rectangle           draw-rectangle
circle              draw-ellipse draw-circle
polygon             draw-polygon
number-circle-one   draw-number
drop-half           edit-opacity edit-opacity-half pixelate blurfx blurimage
crop                transform-crop transform-crop-and-resize trim-margins trim-to-selection
flip-horizontal     object-flip-horizontal transform-flip-horizontal
flip-vertical       object-flip-vertical transform-flip-vertical
perspective         transform-shear-perspective
selection-all       edit-select-all gtk-select-all edit-select
selection-slash     edit-select-none
selection-inverse   edit-select-invert
selection           select-rectangular select-rectangle
cursor              edit-select-pointer pointer-cursor followmouse
align-left          align-horizontal-left
align-center-horizontal align-horizontal-center
align-right         align-horizontal-right
align-top           align-vertical-top
align-center-vertical align-vertical-center
align-bottom        align-vertical-bottom
ruler               show-guides show-ruler
grid-four           show-grid
stack               layer-new layer-visible object-group
circle-half         contrast color-mode-black-white color-mode-invert-image color-mode-invert-text invertimage view-readermode
cloud-slash         offline
caret-line-up       collapse
caret-line-down     expand
bomb                edit-bomb
magnet              snap-angle
paint-brush         format-stroke-color
arrows-in-cardinal  zoom-out-map
pen                 tool_pen
rows                view-continuous
star                star-new
compass             image-navigator
text-t              view-media-genre
hash                view-media-playcount
crosshair-simple    debug-run-cursor
bounding-box        dialog-transform
swatches            color-mode-hue-shift-positive color-mode-hue-shift-negative
file                view-pages-single
scroll              view-pages-continuous
book-open           page-2sides book-open-pages
scan                document-scan
file-text           document-text view-text
archive             archive-insert archive-insert-directory folder-stash
tray-arrow-up       archive-extract vcs-stash-pop
tray-arrow-down     vcs-stash
trash               archive-remove
plugs-connected     network-connect gtk-connect
plugs               network-disconnect gtk-disconnect
crosshair           find-location gps
map-pin             mark-location map-pin-location
globe               globe internet-services set-language internet-amarok
calendar-blank      view-calendar view-calendar-month view-calendar-agenda
calendar-dots       change-date view-calendar-week view-calendar-workweek view-calendar-list
calendar-dot        go-jump-today view-calendar-day
calendar-check      view-calendar-upcoming-days view-pim-calendar view-calendar-tasks
calendar-plus       appointment-new resource-calendar-insert
list-checks         view-pim-tasks view-task checkbox-list
clock               player-time view-time-schedule appointment-soon
timer               chronometer
phone.fill          call-start call-incoming
phone-disconnect.fill call-stop
user                user-identity system-user-list-one
users               system-users system-user-list user-others
user-gear           system-user-prompt
squares-four        widget-alternatives
puzzle-piece        plugins
bell                notifications notification-active
bell-slash          notifications-disabled notification-inactive notification-progress-inactive
presentation-chart  view-presentation
chart-pie-slice     office-chart-pie
chart-bar           office-chart-bar view-statistics
chart-line-up       office-chart-line
speaker-high        text-speak
rss                 feed-subscribe
disc                tools-media-optical-burn tools-media-optical-burn-image tools-media-optical-copy
git-branch          vcs-branch code-branch
git-commit          vcs-commit
git-diff            vcs-diff
git-merge           vcs-merge
code                format-text-code code-context code-block code-class quickopen-class code-typedef
function            code-function quickopen-function
brackets-curly      code-variable
arrow-down          gtk-convert-down
arrows-left-right   gtk-convert object-move-horizontal
wallet              wallet-open wallet-closed
plugs-connected     media-mount emblem-mounted
eject               media-unmount emblem-unmounted
password            auto-type
percent             format-number-percent
"""

# ------------------------------------------- things, every size (solid shapes)
STATES = """
seal-check+positive    security-high
shield-warning+neutral security-medium
shield-warning+negative security-low
check-circle+positive  dialog-positive data-success emblem-success task-complete vcs-normal update-none state-ok
warning-circle+negative data-error emblem-error state-error messagebox_critical printer-error
warning+neutral        data-warning emblem-warning state-warning messagebox_warning printer-warning
info+highlight         data-information emblem-information state-information messagebox_info
x-circle+negative      vcs-conflicting vcs-removed
arrow-circle-down+highlight update-low
arrow-circle-down+neutral update-medium
arrow-circle-down+negative update-high
plus-circle+positive   vcs-added emblem-added package-installed-updated
minus-circle+negative  emblem-remove
pencil-simple+neutral  vcs-locally-modified vcs-locally-modified-unstaged
arrow-circle-down+neutral vcs-update-required package-installed-outdated
warning-circle+neutral emblem-important
link-simple            emblem-symbolic-link
share-network          emblem-shared
circle+positive        user-online user-available
circle+neutral         user-away user-idle
minus-circle+negative  user-busy
circle.bold            user-offline user-invisible
image-broken           image-missing
puzzle-piece           package-available install-symbolic
hourglass-medium       process-working
phone-x                call-missed
lock-key               network-secure
usb                    device-notifier
bluetooth              network-bluetooth network-wireless-bluetooth network-bluetooth-inactive
bluetooth-connected    network-bluetooth-activated
bluetooth-slash        network-bluetooth-disabled bluetooth-disabled
network                network-wired-activated network-connect-wired network-idle
network-x              network-wired-disconnected network-wired-unavailable
globe-x                network-offline network-unavailable network-disconnected network-error network-limited
airplane-tilt          network-flightmode-on airplane-mode
airplane-tilt.bold     network-flightmode-off
wifi-slash.bold        network-wireless-off network-wireless-disconnected network-wireless-disabled
wifi-high.bold         network-wireless-on network-wireless-acquiring network-wireless-available
cell-signal-slash      network-mobile-off
cell-signal-full       network-mobile-on network-mobile-100 network-mobile-available
cell-signal-high       network-mobile-80 network-mobile-60
cell-signal-medium     network-mobile-40
cell-signal-low        network-mobile-20
cell-signal-none       network-mobile-0
keyboard               input-keyboard-virtual-on keyboard-layout input-keyboard-color input-keyboard-brightness input-combo-on
keyboard.bold          input-keyboard-virtual-off
arrow-fat-line-up      input-caps-on
numpad                 input-num-on
mouse-middle-click     input-mouse-click-middle
hand-tap               input-touchpad-on
prohibit               input-touchpad-off
device-rotate          rotation-allowed
lock-simple            rotation-locked-portrait rotation-locked-landscape
moon-stars             redshift-status-on
sun-horizon            redshift-status-day
sun                    redshift-status-off
coffee                 system-suspend-inhibited
moon                   system-suspend-uninhibited
rocket-launch          battery-profile-performance
leaf                   battery-profile-powersave
scales                 battery-profile-balanced
video-camera           camera-on camera-ready
video-camera-slash     camera-off
microphone             mic-on mic-ready
keyboard               input-keyboard-battery
mouse                  input-mouse-battery
hard-drive             disk-quota
hard-drive+neutral     disk-quota-low disk-quota-high
hard-drive+negative    disk-quota-critical
clipboard-text         klipper
bell-ringing           appointment-missed
monitor                osd-shutd-laptop osd-shutd-screen
monitor-arrow-up       osd-sbs-left osd-sbs-sright
copy-simple            osd-duplicate
smiley                 face-smile-big face-laughing face-plain face-angel
smiley-sad             face-sad face-worried face-crying
smiley-angry           face-angry face-devilish
smiley-wink            face-wink face-smirk face-raspberry
smiley-nervous         face-surprise face-embarrassed face-uncertain
smiley-x-eyes          face-sick
smiley-sticker         face-cool face-kiss
smiley-meh             face-yawn
sun                    weather-clear weather-clear-wind weather-clear-day
moon                   weather-clear-night weather-clear-wind-night
cloud-sun              weather-few-clouds weather-few-clouds-wind weather-few-clouds-day weather-clouds weather-clouds-wind
cloud-moon             weather-few-clouds-night weather-few-clouds-wind-night weather-clouds-night weather-clouds-wind-night
cloud                  weather-overcast weather-overcast-wind weather-many-clouds weather-many-clouds-wind
cloud-rain             weather-showers weather-showers-scattered weather-showers-scattered-day weather-showers-scattered-night weather-hail weather-freezing-rain weather-showers-day weather-showers-night weather-freezing-rain-day weather-freezing-rain-night weather-freezing-scattered-rain weather-freezing-scattered-rain-day weather-freezing-scattered-rain-night
cloud-snow             weather-snow weather-snow-rain weather-snow-scattered weather-snow-scattered-day weather-snow-scattered-night weather-snow-day weather-snow-night
cloud-lightning        weather-storm weather-storm-day weather-storm-night weather-freezing-scattered-rain-storm weather-freezing-scattered-rain-storm-day weather-freezing-scattered-rain-storm-night weather-freezing-storm weather-freezing-storm-day weather-freezing-storm-night weather-showers-scattered-storm weather-showers-scattered-storm-day weather-showers-scattered-storm-night weather-snow-scattered-storm weather-snow-scattered-storm-day weather-snow-scattered-storm-night weather-snow-storm weather-snow-storm-day weather-snow-storm-night
cloud-fog              weather-fog weather-mist
cloud-x                weather-none-available
"""

# ---------------- small sizes only (up to 31 px): the same names have a
# coloured drawing at larger sizes (folders, devices, applications, settings)
SMALL = """
house                  user-home folder-home
monitor                user-desktop folder-desktop
file-text              folder-documents folder-txt folder-text
download-simple.bold   folder-download folder-downloads
music-notes            folder-music folder-sound folder-audio
image                  folder-pictures folder-images folder-image folder-photos
film-strip             folder-videos folder-video folder-movies
file-dashed            folder-templates
users-three            folder-publicshare folder-public
share-network          folder-remote folder-network network-workgroup
code.bold              folder-development folder-code folder-script folder-projects
clock-counter-clockwise folder-recent
cloud                  folder-cloud folder-onedrive folder-nextcloud
game-controller        folder-games
git-branch             folder-git
star                   folder-favorites folder-important folder-bookmark
device-mobile          kdeconnect
envelope-simple        folder-mail
printer                folder-print
trash.bold             user-trash user-trash-empty
trash                  user-trash-full
hard-drive             drive-harddisk drive-harddisk-solidstate drive-harddisk-system drive-partition drive-harddisk-root drive-harddisk-usb
hard-drives            drive-multidisk
usb.bold               drive-removable-media drive-removable-media-usb drive-removable-media-usb-pendrive media-removable media-flash
laptop                 computer computer-laptop
desktop                computer-desktop video-display preferences-desktop-display preferences-desktop-display-randr
gear                   preferences-system applications-system
clock                  preferences-system-time preferences-desktop-time
info                   hwinfo preferences-system-details
sun-horizon            preferences-desktop-display-nightcolor
arrow-circle-down      system-software-update
calendar-blank         office-calendar
address-book           x-office-address-book
globe                  applications-internet
headphones             applications-multimedia
code.bold              applications-development
paint-brush            applications-graphics
squares-four           applications-other
"""

# ------ devices and settings: symbol up to 31 px, the common tile above.
# The first word is the colour of the tile's symbol (TILE_COLORS in icons.py).
TILES = """
blue    network                network-wired
blue    wifi-high.bold         network-wireless preferences-system-network preferences-system-network-connection
blue    broadcast              network-wireless-hotspot
violet  shield-check           network-vpn
blue    share-network          org.kde.plasma.networkmanagement knetattach
slate   cell-signal-full       network-modem
slate   sim-card               auth-sim
slate   hard-drives            network-server server-database
slate   speaker-hifi           audio-speakers audio-card-speakers
violet  headphones             audio-headphones audio-headphones-bluetooth
violet  headset                audio-headset
slate   circuitry              audio-card
violet  camera                 camera-photo
violet  webcam                 camera-web
violet  video-camera           camera-video
slate   disc                   media-optical media-optical-dvd media-optical-data media-optical-audio media-optical-video media-optical-recordable media-optical-blu-ray media-optical-mixed-cd drive-optical gtk-cdrom
slate   sim-card               media-flash-sd-mmc media-flash-smart-media media-flash-memory-stick
violet  music-notes-simple     multimedia-player
slate   device-mobile          smartphone phone phone-apple-iphone phone-battery
slate   printer                printer printer-laser preferences-devices-printer org.kde.plasma.printmanager
slate   scan.bold              scanner
slate   keyboard               input-keyboard input-keyboard-virtual input-dialpad preferences-desktop-keyboard
slate   mouse                  input-mouse preferences-desktop-mouse
slate   hand-tap               input-touchpad preferences-desktop-touchpad preferences-desktop-touchscreen input-touchscreen
slate   pencil-simple-line     input-tablet preferences-desktop-tablet
slate   game-controller        input-gaming preferences-desktop-gaming
slate   television             video-television
slate   cpu                    cpu org.kde.plasma.systemmonitor.cpu
slate   memory                 memory org.kde.plasma.systemmonitor.memory media-memory
slate   graphics-card          video-card video-card-inactive
green   battery-full           battery battery-ups org.kde.plasma.battery
green   lightning              preferences-system-power-management
blue    bluetooth              preferences-system-bluetooth org.kde.plasma.bluetooth
red     speaker-high           preferences-desktop-sound preferences-desktop-multimedia multimedia-volume-control kmix org.kde.plasma.volume
blue    person-arms-spread     preferences-desktop-accessibility kaccess
violet  paint-brush            preferences-desktop-theme preferences-desktop-theme-global preferences-desktop-plasma preferences-desktop-appearance
violet  palette                preferences-desktop-color preferences-desktop-display-color
violet  swatches               preferences-desktop-theme-applications gtkconfig kde-gtk-config
violet  layout                 preferences-desktop-plasma-theme
violet  app-window             preferences-desktop-theme-windowdecorations
violet  text-aa                preferences-desktop-font preferences-desktop-font-installer kfontview
violet  shapes                 preferences-desktop-icons
violet  cursor                 preferences-desktop-cursors
violet  image                  preferences-desktop-wallpaper org.kde.plasma.mediaframe
violet  sparkle                preferences-desktop-effects preferences-desktop-animations
violet  circle-notch.bold      preferences-system-splash
orange  bell                   preferences-desktop-notification preferences-desktop-notification-bell org.kde.plasma.notifications
orange  smiley                 preferences-desktop-emoticons
blue    globe                  preferences-desktop-locale
blue    translate              preferences-desktop-locale-translate applications-education-language
slate   app-window             preferences-system-windows preferences-system-windows-actions preferences-system-windows-behavior
slate   cards                  preferences-system-tabbox preferences-tabs org.kde.plasma.windowlist
slate   squares-four           preferences-desktop-virtual org.kde.plasma.pager org.kde.plasma.minimizeall
violet  circles-three-plus     preferences-desktop-activities org.kde.plasma.activitypager org.kde.plasma.showActivityManager
violet  tabs                   org.kde.plasma.activitybar
slate   command                preferences-desktop-keyboard-shortcut
slate   cursor-click           preferences-desktop-navigation preferences-scroll
blue    file-text              preferences-desktop-filetype-association
blue    star                   preferences-desktop-default-applications
blue    magnifying-glass.bold  preferences-desktop-baloo preferences-desktop-search plasma-search baloo krunner preferences-web-browser-shortcuts
blue    user                   preferences-desktop-user preferences-system-users kuser system-users-tile
slate   password               preferences-desktop-user-password preferences-system-login dialog-password
green   shield-check           preferences-security
slate   lock-simple            preferences-desktop-screensaver org.kde.plasma.lock_logout
slate   hard-drive             preferences-system-disks
slate   gear-six               preferences-system-session-services kded5 preferences-system-performance ksmserver
slate   sliders-horizontal     preferences-other preferences-desktop preferences-desktop-peripherals
violet  sparkle                preferences-system-windows-effect-blur preferences-system-windows-effect-contrast preferences-system-windows-effect-coverswitch preferences-system-windows-effect-cubeslide preferences-system-windows-effect-desktopgrid preferences-system-windows-effect-dialog-parent preferences-system-windows-effect-diminactive preferences-system-windows-effect-dimscreen preferences-system-windows-effect-fade preferences-system-windows-effect-fadedesktop preferences-system-windows-effect-fallapart preferences-system-windows-effect-flipswitch preferences-system-windows-effect-glide preferences-system-windows-effect-highlightwindow preferences-system-windows-effect-invert preferences-system-windows-effect-kscreen preferences-system-windows-effect-login preferences-system-windows-effect-logout preferences-system-windows-effect-magiclamp preferences-system-windows-effect-magnifier preferences-system-windows-effect-maximize preferences-system-windows-effect-minimize preferences-system-windows-effect-mouseclick preferences-system-windows-effect-mousemark preferences-system-windows-effect-presentwindows preferences-system-windows-effect-resize preferences-system-windows-effect-scale-in preferences-system-windows-effect-screenedge preferences-system-windows-effect-screenshot preferences-system-windows-effect-showfps preferences-system-windows-effect-showpaint preferences-system-windows-effect-slide preferences-system-windows-effect-slideback preferences-system-windows-effect-slidingpopups preferences-system-windows-effect-startupfeedback preferences-system-windows-effect-thumbnailaside preferences-system-windows-effect-trackmouse preferences-system-windows-effect-translucency preferences-system-windows-effect-windowaperture preferences-system-windows-effect-wobblywindows preferences-system-windows-effect-zoom
slate   funnel                 preferences-desktop-filter
slate   linux-logo             preferences-system-linux
slate   headset                hands-free
violet  paint-brush            breeze-settings
slate   corners-out.bold       preferences-desktop-gestures-screenedges
slate   hand-swipe-right       preferences-desktop-gestures-touch
slate   cpu                    preferences-devices-cpu
blue    folder-user            preferences-system-network-sharing
blue    network                network-card
orange  thermometer            temperature-normal
orange  sun-horizon            lighttable
blue    clock-counter-clockwise.bold nepomuk
slate   puzzle-piece           preferences-plugin
blue    chat-text              preferences-desktop-feedback
blue    speaker-simple-high    preferences-desktop-text-to-speech
slate   desktop                xorg wayland kwin plasmashell
blue    squares-four           org.kde.plasma.kickerdash applications-all
blue    list-dashes.bold       org.kde.plasma.kicker org.kde.plasma.kickofflegacy kmenuedit preferences-desktop-menu-edit
blue    rocket-launch          org.kde.plasma.kickoff org.kde.plasma.quicklaunch fork
slate   clock                  org.kde.plasma.analogclock clock kalarm
slate   clock-clockwise.bold   org.kde.plasma.digitalclock org.kde.plasma.fuzzyclock
slate   timer                  org.kde.plasma.timer
slate   binary.bold            org.kde.plasma.binaryclock
slate   calculator             org.kde.plasma.calculator
red     calendar-dots          org.kde.plasma.calendar org.kde.plasma.date
orange  note                   org.kde.plasma.notes
orange  lightbulb              ktip
blue    clipboard-text         org.kde.plasma.clipboard
violet  eyedropper             org.kde.plasma.colorpicker
blue    usb.bold               org.kde.plasma.devicenotifier
green   chart-pie-slice        org.kde.plasma.diskquota
green   vault                  org.kde.plasma.vault
blue    user-switch            org.kde.plasma.userswitcher
violet  image-square           org.kde.plasma.frame
slate   line-vertical.bold     filename-divider
blue    folder                 org.kde.plasma.folder
slate   dots-three.bold        org.kde.plasma.systemtray
slate   browsers               org.kde.plasma.icontasks org.kde.plasma.taskmanager
green   gauge                  org.kde.plasma.systemloadviewer org.kde.plasma.systemmonitor ksysguardd
green   arrows-down-up.bold    org.kde.plasma.systemmonitor.net
green   hard-drive             org.kde.plasma.systemmonitor.diskactivity org.kde.plasma.systemmonitor.diskusage
violet  smiley                 org.kde.plasma.comic
orange  puzzle-piece           org.kde.plasma.fifteenpuzzle fifteenpuzzle
red     music-notes            mediacontrol org.kde.plasma.mediacontroller
green   wallet                 kwalletmanager org.kde.kwalletmanager5 kwalletmanager5
blue    magnifying-glass.bold  org.kde.kfind kfind
violet  eyedropper             kcolorchooser org.kde.kcolorchooser
violet  text-t.bold            accessories-character-map kcharselect org.kde.kcharselect
red     disc                   k3b
orange  broom                  sweeper org.kde.sweeper
slate   key                    kleopatra org.kde.kleopatra seahorse org.gnome.seahorse.Application
blue    git-diff.bold          kompare kdiff3 org.kde.kompare
violet  film-slate             kdenlive org.kde.kdenlive
blue    article                kontact
orange  check-square           korg-todo
slate   archive                kup
violet  ruler                  kruler org.kde.kruler
slate   network                network-manager nm-connection-editor
red     speaker-hifi           pavucontrol pavucontrol-qt org.pulseaudio.pavucontrol
blue    briefcase              applications-office
orange  game-controller        applications-games
blue    toolbox                applications-utilities applications-accessories
green   flask                  applications-science
blue    graduation-cap         applications-education
slate   terminal.bold          system-run
slate   compass-tool           applications-engineering
violet  notebook               kjots org.kde.kjots
blue    book-open-text         accessories-dictionary
"""


# ------------------------------------------------------------ reading
def parse(table, weight, tile=False):
    """[(colour of the tile, glyph, weight, mirrored, semantic colour, [names])]"""
    rows = []
    for line in table.strip().splitlines():
        words = line.split()
        if not words:
            continue
        color = words.pop(0) if tile else None
        glyph, *names = words
        glyph, _, semantic = glyph.partition("+")
        mirrored = glyph.endswith(">")
        glyph = glyph.rstrip(">")
        glyph, _, own = glyph.partition(".")
        rows.append((color, glyph, own or weight, mirrored, semantic, names))
    return rows


TABLES = {
    "actions": parse(ACTIONS, "bold"),
    "states": parse(STATES, "fill"),
    "small": parse(SMALL, "fill"),
    "tiles": parse(TILES, "fill", tile=True),
}
# glyphs used by the drawings of this file and of icons.py
EXTRA = [("wifi-high", "bold"), ("wifi-medium", "bold"), ("wifi-low", "bold"), ("wifi-none", "bold"),
         ("microphone", "bold"), ("microphone-slash", "bold"), ("sun", "fill"),
         ("sun-dim", "bold"), ("sun-dim", "fill"), ("lock-simple", "fill"), ("lightning", "fill"), ("info", "fill"), ("question", "fill"),
         ("warning", "fill"), ("x-circle", "fill")]


# glyph drawn on the coloured folders and pages of icons.py -> Phosphor name
EMBLEMS = {
    "home": "house", "desktop": "monitor", "documents": "file-text", "download": "download-simple",
    "music": "music-notes", "pictures": "image", "videos": "film-strip", "templates": "file-dashed",
    "public": "users-three", "network": "globe", "share": "share-network", "code": "code",
    "recent": "clock-counter-clockwise", "cloud": "cloud", "games": "game-controller", "git": "git-branch",
    "star": "star", "mail": "envelope-simple", "print": "printer", "box": "package", "grid": "table",
    "slides": "presentation-chart", "font": "text-aa", "disc": "disc",
}


def used():
    return sorted({(g, w) for rows in TABLES.values() for _, g, w, *_ in rows} | set(EXTRA)
                  | {(g, "bold" if g in ("code", "download-simple") else "fill") for g in EMBLEMS.values()})


def emblem(name):
    """Path of a glyph drawn on a folder or a page."""
    g = EMBLEMS[name]
    return path(g, "bold" if g in ("code", "download-simple") else "fill")


_glyphs = None


def path(glyph, weight):
    global _glyphs
    if _glyphs is None:
        with open(SRC) as f:
            _glyphs = json.load(f)
    return _glyphs[weight][glyph]


# ------------------------------------------------------------ drawing
# GTK recolours the "-symbolic" names through its own classes
GTK_CLASS = {"negative": " error", "neutral": " warning", "positive": " success"}
KDE_CLASS = {"": "Text", "negative": "NegativeText", "neutral": "NeutralText", "positive": "PositiveText",
             "highlight": "Highlight"}
KDE_COLOR = {"": "#232629", "negative": "#E5484D", "neutral": "#F5A524", "positive": "#30A46C",
             "highlight": "#4781FF"}


def symbol(body, semantic="", box="0 0 256 256"):
    """One colour that follows the colour scheme. Filled paths only: GTK fills
    whatever it recolours, lines would turn into blobs."""
    cls = "ColorScheme-" + KDE_CLASS[semantic]
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="{box}">\n'
            f'<style id="current-color-scheme" type="text/css">.{cls} {{ color:{KDE_COLOR[semantic]}; }}</style>\n'
            f'<g class="{cls}{GTK_CLASS.get(semantic, "")}" fill="currentColor">{body}</g>\n</svg>\n')


def shape(glyph, weight, mirrored=False, opacity=None, transform=None):
    extra = ' transform="matrix(-1 0 0 1 256 0)"' if mirrored else ""
    if transform:
        extra = f' transform="{transform}"'
    if opacity:
        extra += f' fill-opacity="{opacity}"'
    return f'<path d="{path(glyph, weight)}"{extra}/>'


def round_rect(x, y, w, h, r, hole=False):
    """Path data; a hole turns the other way, so that it stays empty."""
    r = min(r, w / 2, h / 2)
    n = "{:.4g}".format
    if hole:
        return (f"M{n(x + r)} {n(y)}A{n(r)} {n(r)} 0 0 0 {n(x)} {n(y + r)}V{n(y + h - r)}"
                f"A{n(r)} {n(r)} 0 0 0 {n(x + r)} {n(y + h)}H{n(x + w - r)}"
                f"A{n(r)} {n(r)} 0 0 0 {n(x + w)} {n(y + h - r)}V{n(y + r)}"
                f"A{n(r)} {n(r)} 0 0 0 {n(x + w - r)} {n(y)}Z")
    return (f"M{n(x + r)} {n(y)}H{n(x + w - r)}A{n(r)} {n(r)} 0 0 1 {n(x + w)} {n(y + r)}V{n(y + h - r)}"
            f"A{n(r)} {n(r)} 0 0 1 {n(x + w - r)} {n(y + h)}H{n(x + r)}"
            f"A{n(r)} {n(r)} 0 0 1 {n(x)} {n(y + h - r)}V{n(y + r)}A{n(r)} {n(r)} 0 0 1 {n(x + r)} {n(y)}Z")


def battery(level, charging=False):
    """level: 0 to 100, by tens."""
    w = 172 if not charging else 148
    d = round_rect(20, 76, w, 104, 30) + round_rect(40, 96, w - 40, 64, 13, hole=True)
    inner = w - 64
    if level > 0:
        d += round_rect(52, 108, max(16, inner * level / 100), 40, 6)
    body = f'<path d="{d}"/>'
    if charging:
        body += shape("lightning", "fill", transform="translate(156 72) scale(0.44)")
    else:
        body += f'<path d="{round_rect(202, 104, 20, 48, 10)}"/>'
    low = "negative" if level <= 10 and not charging else ""
    return symbol(body, low)


def wifi(level, locked=False):
    """level: 0 to 4 arcs lit; the others stay visible, dimmed."""
    lit = ("wifi-none", "wifi-low", "wifi-medium", "wifi-high", "wifi-high")[level]
    tr = "translate(-4 -4) scale(0.92)" if locked else None
    body = ""
    if level < 3:
        body += shape("wifi-high", "bold", opacity=0.3, transform=tr)
    body += shape(lit, "bold", transform=tr)
    if locked:
        body += shape("lock-simple", "fill", transform="translate(144 140) scale(0.44)")
    return symbol(body)


def drawn():
    """Symbols that are not one glyph: [(name, svg, [aliases])]"""
    out = []
    for level in range(0, 101, 10):
        names = {0: ["battery-empty"], 10: ["battery-caution"], 20: ["battery-low"], 60: ["battery-good"],
                 100: ["battery-full"]}.get(level, [])
        n = f"battery-{level:03d}"
        out.append((n, battery(level), names))
        out.append((n + "-charging", battery(level, True), [a + "-charging" for a in names]
                    + (["battery-full-charged"] if level == 100 else [])))
    out.append(("battery-missing", symbol(
        f'<path d="{round_rect(20, 76, 172, 104, 30)}{round_rect(40, 96, 132, 64, 13, hole=True)}" fill-opacity="0.45"/>'
        f'<path d="{round_rect(202, 104, 20, 48, 10)}" fill-opacity="0.45"/>'), []))
    for i, (pct, word) in enumerate(((0, "none"), (20, "weak"), (40, "ok"), (60, "good"), (80, None), (100, "excellent"))):
        level = (0, 1, 2, 2, 3, 3)[i]
        a = [f"network-wireless-connected-{pct:02d}"]
        if word:
            a.append(f"network-wireless-signal-{word}")
        if pct == 100:
            a.append("network-wireless-connected")
        out.append((f"network-wireless-{pct}", wifi(level), a))
        out.append((f"network-wireless-{pct}-locked", wifi(level, True), []))
    return out
