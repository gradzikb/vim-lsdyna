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

function parser#element#discrete#Discrete() dict

  "-----------------------------------------------------------------------------
  " Class:
  "   Represent *ELEMENT_DISCRETE object.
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
  s:cards = [function('s:Card1')]
  if kw.name =~? '_LCO' 
    call add(s:cards, function('s:Card2'))
  endif

  s:layout += [[{header: 'kwname', len: 80, type: 'C'}]]
  var dlnr = 0
  for i in range(1, kw.lines->len() - 1)
    # $ ------------------------------------------------------------------------
    if kw.lines[i][0] == '$'
      s:CardComment()
    # CARD ---------------------------------------------------------------------
    else
      call(s:cards[dlnr], [intw])
      # if last line in block count block datalines from start
      dlnr = dlnr == s:cards->len() - 1 ? 0 : dlnr + 1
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

def s:Card1(intw: number)
  var card = [
    {header:    'eid', len: intw, type: 'I'},
    {header:    'pid', len: intw, type: 'I'},
    {header:     'n1', len: intw, type: 'I'},
    {header:     'n2', len: intw, type: 'I'},
    {header:    'vid', len: intw, type: 'I'},
    {header:      's', len:   16, type: 'F'},
    {header:     'pf', len: intw, type: 'I'},
    {header: 'offset', len:   16, type: 'F'},
    ]
  call add(s:layout, card)
enddef

def s:Card2(intw: number)
  var card = [
    {header:   'lcid', len: 10, type: 'I'},
    {header: 'lciddr', len: 10, type: 'I'},
    ]
  call add(s:layout, card)
enddef

"-------------------------------------EOF---------------------------------------
