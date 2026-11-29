"-------------------------------------BOF---------------------------------------
"
" Vim filetype plugin file
"
" Language:     VIM Script
" Filetype:     LS-Dyna FE solver input file
" Maintainer:   Bartosz Gradzik <bartosz.gradzik@hotmail.com>
" Last Change:  30.06.2022
"
"-------------------------------------------------------------------------------

let s:cards  = []
let s:layout = []
let s:cardc  = []
let s:card2  = []
let s:card2  = []

"-------------------------------------------------------------------------------
"    CLASS
"-------------------------------------------------------------------------------

function parser#element#solid#Solid() dict

  "-----------------------------------------------------------------------------
  " Class:
  "   Represent *ELEMENT_SOLID object.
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

def s:Layout(self: dict<any>)

  #-----------------------------------------------------------------------------
  # Method:
  #   Set self.layout member.
  #-----------------------------------------------------------------------------

  s:cards  = []
  s:layout = []

  # integer field width
  var intw = self.name =~? '%\s*$' ? 10 : 8

  # set card functions base on keyword options
  # CARD COMMENT ---------------------------------------------------------------
  s:cardc = [
    {header: 'comment', len: 80, type: 'C'},
    ]
  # CARD1 ----------------------------------------------------------------------
  s:cards += [function('s:Card1')]
  s:card1 = [
    {header: 'eid', len: intw, type: 'I'},
    {header: 'pid', len: intw, type: 'I'},
    ]
  # CARD2 ----------------------------------------------------------------------
  s:cards += [function('s:Card2')]
  s:card2 = [
    {header:  'n1', len: intw, type: 'I'},
    {header:  'n2', len: intw, type: 'I'},
    {header:  'n3', len: intw, type: 'I'},
    {header:  'n4', len: intw, type: 'I'},
    {header:  'n5', len: intw, type: 'I'},
    {header:  'n6', len: intw, type: 'I'},
    {header:  'n7', len: intw, type: 'I'},
    {header:  'n8', len: intw, type: 'I'},
    {header:  'n9', len: intw, type: 'I'},
    {header: 'n10', len: intw, type: 'I'},
    ]

  #-----------------------------------------------------------------------------
  s:layout += [[{header: 'kwname', len: 80, type: 'C'}]]
  var dlnr = 0
  for i in range(1, self.lines->len() - 1)
    # $ ------------------------------------------------------------------------
    if self.lines[i][0] == '$'
      s:CardComment()
    # CARD ---------------------------------------------------------------------
    else
      call(s:cards[dlnr], [])
      # if last line in block count block datalines from start
      dlnr = dlnr == s:cards->len() - 1 ? 0 : dlnr + 1
    endif
  endfor

  self.layout = s:layout

enddef

"-------------------------------------------------------------------------------
"    Card functions
"-------------------------------------------------------------------------------

def s:CardComment()
  add(s:layout, s:cardc)
enddef

def s:Card1()
  add(s:layout, s:card1)
enddef

def s:Card2()
  add(s:layout, s:card2)
enddef

"-------------------------------------EOF---------------------------------------
