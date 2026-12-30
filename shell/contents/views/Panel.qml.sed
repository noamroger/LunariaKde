# A floating panel keeps floating popups (a gap above the bar and four round
# corners) even while a window touches the bar, as in desktop mode; stock
# Plasma glues them to the bar with square corners.
s/floatingApplets = (panel\.floatingApplets \&\& !floating)$/floatingApplets = floating || panel.floatingApplets/
