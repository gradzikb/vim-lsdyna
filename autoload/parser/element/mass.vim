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

function parser#element#mass#Mass() dict

  "-----------------------------------------------------------------------------
  " Class:
  "   Represent *ELEMENT_MASS object.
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

  # integer field width
  var intw = kw.name =~? '%\s*$' ? 10 : 8

  # set card functions base on keyword options
  s:cards = []
  if kw.name =~? '_NODE_SET'
    call add(s:cards, function('s:Card1b'))
  else
    call add(s:cards, function('s:Card1a'))
  endif

  s:layout += [[{header: 'kwname', len: 80, type: 'C'}]]
  for i in range(1, kw.lines->len() - 1)
    # $ ------------------------------------------------------------------------
    if kw.lines[i][0] == '$'
      s:CardComment()
    # CARD ---------------------------------------------------------------------
    else
      call(s:cards[0], [intw])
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

def s:Card1a(intw: number)
  var card = [
    {header:    'eid', len: intw, type: 'I'},
    {header:    'nid', len: intw, type: 'I'},
    {header:   'mass', len:   16, type: 'F'},
    {header:    'pid', len: intw, type: 'I'},
    ]
  call add(s:layout, card)
enddef

def s:Card1b(intw: number)
  var card = [
    {header:    'eid', len: intw, type: 'I'},
    {header:   'nsid', len: intw, type: 'I'},
    {header:   'mass', len:   16, type: 'F'},
    {header:    'pid', len: intw, type: 'I'},
    ]
  call add(s:layout, card)
enddef

"-------------------------------------EOF---------------------------------------
