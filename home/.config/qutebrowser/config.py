# qutebrowser: a browser you drive with vim keys.
# Lives in ~/git/personalemacs/home/.config/qutebrowser/config.py; setup.py
# links it to ~/.config/qutebrowser/config.py. After editing it, reload a
# running qutebrowser with :config-source (or the key ,r below).
#
# The vim keys are qutebrowser's own defaults, kept as they are:
#   j k / h l      scroll down up / left right     gg G   top / bottom
#   Ctrl-d Ctrl-u  half a page down / up            /  n N search
#   f / F          follow a link / in a new tab     H L    back / forward
#   o / O          open a page / in a new tab       J K    next / previous tab
#   d / u          close tab / reopen it            gJ gK  move the tab right / left
#   yy / pp        copy the URL / open the copied one
#   3 T            go to tab 3 (tab titles show their number)
#   i, Esc         typing into the page / back to normal mode
#   v              select text with the keyboard (y copies it)
#   :              command line (:help lists everything)
# docs/cheatsheet.md has these, plus the Emacs keys below.

# Settings come only from this file: anything changed with :set while the
# browser is open goes away on restart.
config.load_autoconfig(False)

# ---- Emacs ---------------------------------------------------------------
# Ctrl-e while typing in a box on a page (insert mode) opens the text in
# Emacs, at the cursor. :wq in Emacs puts it back into the page; :q! leaves
# the page as it was. --alternate-editor= (empty) starts the Emacs daemon
# if it isn't running.
c.editor.command = ['emacsclient', '-c', '--alternate-editor=', '+{line}:{column}', '{file}']

# ,e  edit the current URL in Emacs, then go there
config.bind(',e', 'edit-url')
# ,E  the same page, opened in Emacs's own browser (eww)
config.bind(',E', 'spawn emacsclient -n --alternate-editor= --eval "(eww \\"{url}\\")"')
# ,s  the page's source, in Emacs
config.bind(',s', 'view-source --edit')
# ,r  reload this file
config.bind(',r', 'config-source')

# ---- more vim ------------------------------------------------------------
# Esc in normal mode also clears search highlights and messages.
config.bind('<Escape>', 'clear-keychain ;; search ;; fullscreen --leave ;; clear-messages')

# ---- searching -----------------------------------------------------------
# o, then a word and a search: "o g some thing" searches Google.
# Without one of these words, DEFAULT is used.
c.url.searchengines = {
    'DEFAULT': 'https://duckduckgo.com/?q={}',
    'g': 'https://www.google.com/search?q={}',
    'gh': 'https://github.com/search?q={}&type=repositories',
    'w': 'https://en.wikipedia.org/wiki/Special:Search?search={}',
    'yt': 'https://www.youtube.com/results?search_query={}',
    'ti': 'https://www.ti.com/sitesearch/en-us/docs/universalsearch.tsp?searchTerm={}',
}
c.url.start_pages = ['https://duckduckgo.com']
c.url.default_page = 'https://duckduckgo.com'

# ---- look ----------------------------------------------------------------
# Same font as Emacs (Space Mono, from setup's fonts step).
c.fonts.default_family = ['Space Mono', 'DejaVu Sans Mono', 'monospace']
c.fonts.default_size = '11pt'
# Pages that have a dark version show it.
c.colors.webpage.preferred_color_scheme = 'dark'
c.colors.webpage.bg = '#1e1e1e'
c.scrolling.smooth = True
c.tabs.show = 'multiple'

# ---- behaviour -----------------------------------------------------------
# Open tabs come back after a restart.
c.auto_save.session = True
c.downloads.location.directory = '~/Downloads'
c.downloads.location.prompt = False
