# A floating panel keeps floating popups (a gap above the bar and four round
# corners) even while a window touches the bar, as in desktop mode; stock
# Plasma glues them to the bar with square corners.
s/floatingApplets = (panel\.floatingApplets \&\& !floating)$/floatingApplets = floating || panel.floatingApplets/
# In edit mode, stock spacers are a solid block of the accent colour: soften it.
# A colour can only be changed on an item that stops inheriting the theme, so
# the other colours are handed down by name.
/^        id: containmentParent$/a\
        Kirigami.Theme.inherit: !(root.containment?.plasmoid?.corona?.editMode ?? false)\
        Kirigami.Theme.textColor: root.Kirigami.Theme.textColor\
        Kirigami.Theme.disabledTextColor: root.Kirigami.Theme.disabledTextColor\
        Kirigami.Theme.backgroundColor: root.Kirigami.Theme.backgroundColor\
        Kirigami.Theme.alternateBackgroundColor: root.Kirigami.Theme.alternateBackgroundColor\
        Kirigami.Theme.hoverColor: root.Kirigami.Theme.hoverColor\
        Kirigami.Theme.focusColor: root.Kirigami.Theme.focusColor\
        Kirigami.Theme.positiveTextColor: root.Kirigami.Theme.positiveTextColor\
        Kirigami.Theme.neutralTextColor: root.Kirigami.Theme.neutralTextColor\
        Kirigami.Theme.negativeTextColor: root.Kirigami.Theme.negativeTextColor\
        Kirigami.Theme.highlightColor: Qt.alpha(root.Kirigami.Theme.highlightColor, 0.3)
