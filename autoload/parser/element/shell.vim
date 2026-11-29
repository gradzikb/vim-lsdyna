"-------------------------------------BOF---------------------------------------
"
" Vim filetype plugin file
"
" Language:     VIM Script
" Filetype:     LS-Dyna FE solver input file
" Maintainer:   Bartosz Gradzik <bartosz.gradzik@hotmail.com>
" Last Change:  30.06.2022
"-------------------------------------------------------------------------------

let s:card2add = v:false

"-------------------------------------------------------------------------------
"    CLASS
"-------------------------------------------------------------------------------

function parser#element#shell#Shell() dict

  " ----------------------------------------------------------------------------
  " Class:
  "   Represent *ELEMENT_SHELL object.
  " ----------------------------------------------------------------------------

  " get rid of members/mehods you do not want to inherit
  call filter(self, 'v:key[0] != "_"')

  " ----------------------------------------------------------------------------
  " members
  let self.qftype = 'U'

  " ----------------------------------------------------------------------------
  " methods
  let self.Layout = function('s:Layout')

  return [self]

endfunction

"------------------------------------------------------------------------------

def s:Layout(self: dict<any>)

  s:layout = []

  # integer field width
  var w = self.name =~? '%\s*$' ? 10 : 8

  # set card functions base on keyword options
  s:cards = []
  s:card2add = v:false
  for option in self.name->split('_')[1 : ]
    if option =~? 'SHELL' 
      s:Card1Set(w)
      add(s:cards, function('s:Card1'))
    elseif !card2add && option =~? 'THICKNESS\|BETA\|MCID' 
      s:Card2Set()
      s:card2add = v:true
      add(s:cards, function('s:Card2'))
    elseif option =~? 'OFFSET'
      s:Card4Set()
      add(s:cards, function('s:Card4'))
    endif
  endfor
  var base_cards = s:cards->copy()

  s:layout += [[{header: 'kwname', len: 80, type: 'C'}]]
  var dlnr = 0
  for i in range(1, len(self.lines) - 1)
    # $ ------------------------------------------------------------------------
    if self.lines[i][0] == '$'
       s:CardComment()
    # CARD ---------------------------------------------------------------------
    else
      call(s:cards[dlnr], [[w, self.lines[i]]])
      # if last line in block count block datalines from start
      if dlnr == s:cards->len() - 1
        dlnr = 0
        s:cards = base_cards
      else
        dlnr += 1
      endif
    endif
  endfor

  self.layout = s:layout

enddef

"-------------------------------------------------------------------------------
"    Card functions
"-------------------------------------------------------------------------------

" splitting s:layout to two function 'Cardx' and 'CardxSet' speed up execution
" time. 'cardx' list is set one time and later only references to it are used.

def s:Card1Set(intw: number)
  s:card1 = [
    {header: 'eid', len: intw, type: 'I'},
    {header: 'pid', len: intw, type: 'I'},
    {header:  'n1', len: intw, type: 'I'},
    {header:  'n2', len: intw, type: 'I'},
    {header:  'n3', len: intw, type: 'I'},
    {header:  'n4', len: intw, type: 'I'},
    {header:  'n5', len: intw, type: 'I'},
    {header:  'n6', len: intw, type: 'I'},
    {header:  'n7', len: intw, type: 'I'},
    {header:  'n8', len: intw, type: 'I'},
    ]
enddef

def s:Card2Set()
  s:card2 = [
    {header:     'thic1', len: 16, type: 'F'},
    {header:     'thic2', len: 16, type: 'F'},
    {header:     'thic3', len: 16, type: 'F'},
    {header:     'thic4', len: 16, type: 'F'},
    {header: 'beta/mcid', len: 16, type: 'F'},
    ]
enddef

def s:Card3Set()
  s:card3 = [
    {header: 'thic5', len: 16, type: 'F'},
    {header: 'thic6', len: 16, type: 'F'},
    {header: 'thic7', len: 16, type: 'F'},
    {header: 'thic8', len: 16, type: 'F'},
    ]
enddef

def s:Card4Set()
  s:card4 = [
    {header: 'offset', len: 16, type: 'F'},
    ]
enddef

"-------------------------------------------------------------------------------

def s:CardComment()
  var card = [
          {header: 'comment', len: 80, type: 'C'},
          ]
   add(s:layout, card)
enddef

def s:Card1(args: list<any>)
  var intw = args[0]
  var line = args[1]
  var n5 = line[6 * intw : 7 * intw - 1]->str2nr() 
  if s:card2add && n5 > 0
    s:Card3Set()
    add(s:cards, function('s:Card3'))
  endif
  add(s:layout, s:card1)
enddef

def s:Card2(args: list<any>)
  add(s:layout, s:card2)
enddef

def s:Card3(args: list<any>)
  add(s:layout, s:card3)
enddef

def s:Card4(args: list<any>)
  add(s:layout, s:card4)
enddef

"-------------------------------------EOF---------------------------------------
