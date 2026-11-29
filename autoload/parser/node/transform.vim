"-------------------------------------BOF---------------------------------------
"
" Vim filetype plugin file
"
" Language:     VIM Script
" Filetype:     LS-Dyna FE solver input file
" Maintainer:   Bartosz Gradzik <bartosz.gradzik@hotmail.com>
" Last Change:  30.06.2022
"-------------------------------------------------------------------------------

"-------------------------------------------------------------------------------
"    CLASS
"-------------------------------------------------------------------------------

function parser#node#transform#Transform() dict

  "-----------------------------------------------------------------------------
  " Class:
  "   Represent *NODE_TRANSFORM object.
  "-----------------------------------------------------------------------------

  " get rid of members/mehods you do not want to inherit
  call filter(self, 'v:key[0] != "_"')

  "-----------------------------------------------------------------------------
  " members
  let self.qftype = 'U'

  "-----------------------------------------------------------------------------
  " methods
  let self.Layout = function('s:Layout')

  return [self]

endfunction

"-------------------------------------------------------------------------------
"    METHODS
"-------------------------------------------------------------------------------

def s:Layout(kw: dict<any>)

  #-----------------------------------------------------------------------------
  # Method:
  #   Set kw.layout member.
  #-----------------------------------------------------------------------------

  s:layout = []

  # set card functions base on keyword options
  s:cards = [function('s:Card1')]

  s:layout += [[{header: 'kwname', len: 80, type: 'C'}]]
  for i in range(1, kw.lines->len() - 1)
    # $ ------------------------------------------------------------------------
    if kw.lines[i][0] == '$'
      s:CardComment()
    # CARD ---------------------------------------------------------------------
    else
      call(s:cards[0], [])
    endif
  endfor

  kw.layout = s:layout

enddef

"-------------------------------------------------------------------------------
"    Card functions
"-------------------------------------------------------------------------------

def s:CardComment()
  var card = [
    {header: 'comment', len: 80, type: 'C'},
    ]
  call add(s:layout, card)
enddef

def s:Card1()
  var card = [
    {header: 'trsid', len: 10, type: 'I'},
    {header:  'nsid', len: 10, type: 'I'},
    ]
  call add(s:layout, card)
enddef

"-------------------------------------EOF---------------------------------------
