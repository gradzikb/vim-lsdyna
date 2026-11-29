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

function parser#element#beam#Beam() dict

  "-----------------------------------------------------------------------------
  " Class:
  "   Represent *ELEMENT_BEAM object.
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

  s:layout = []

  # integer field width
  var intw = self.name =~? '%\s*$' ? 10 : 8

  # set card functions base on keyword options
  s:cards = []
  for option in self.name->split('_')[1 : ]
    if option =~? 'BEAM' 
      s:Card1Set(intw)
      add(s:cards, function('s:Card1'))
    elseif option =~? 'THICKNESS' 
      s:Card2Set()
      add(s:cards, function('s:Card2'))
    elseif option =~? 'SECTION'
      s:Card3Set()
      add(s:cards, function('s:Card3'))
    elseif option =~? 'SCALAR'
      s:Card4Set()
      add(s:cards, function('s:Card4'))
    elseif option =~? 'SCALR'
      s:Card5Set()
      add(s:cards, function('s:Card5'))
    elseif option =~? 'PID'
      s:Card6Set(intw)
      add(s:cards, function('s:Card6'))
    elseif option =~? 'OFFSET'
      s:Card7Set()
      add(s:cards, function('s:Card7'))
    elseif option =~? 'ORIENTATION'
      s:Card8Set()
      add(s:cards, function('s:Card8'))
    elseif option =~? 'WARPAGE'
      s:Card9Set(intw)
      add(s:cards, function('s:Card9'))
    elseif option =~? 'ELBOW'
      s:Card10Set(intw)
      add(s:cards, function('s:Card10'))
    endif
  endfor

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

def s:Card1Set(intw: number)
  s:card1 = [
    {header:   'eid', len: intw, type: 'I'},
    {header:   'pid', len: intw, type: 'I'},
    {header:    'n1', len: intw, type: 'I'},
    {header:    'n2', len: intw, type: 'I'},
    {header:    'n3', len: intw, type: 'I'},
    {header:   'rt1', len: intw, type: 'I'},
    {header:   'rr1', len: intw, type: 'I'},
    {header:   'rt2', len: intw, type: 'I'},
    {header:   'rr2', len: intw, type: 'I'},
    {header: 'local', len: intw, type: 'I'},
    ]
enddef

def s:Card2Set()
  s:card2 = [
    {header: 'param1', len: 16, type: 'F'},
    {header: 'param2', len: 16, type: 'F'},
    {header: 'param3', len: 16, type: 'F'},
    {header: 'param4', len: 16, type: 'F'},
    {header: 'param5', len: 16, type: 'F'},
    ]
enddef

def s:Card3Set()
  s:card3 = [
    {header: 'stype', len: 10, type: 'F'},
    {header:    'd1', len: 10, type: 'F'},
    {header:    'd2', len: 10, type: 'F'},
    {header:    'd3', len: 10, type: 'F'},
    {header:    'd4', len: 10, type: 'F'},
    {header:    'd5', len: 10, type: 'F'},
    {header:    'd6', len: 10, type: 'F'},
    ]
enddef

def s:Card4Set()
  s:card4 = [
    {header:   'vol', len: 16, type: 'F'},
    {header:  'iner', len: 16, type: 'F'},
    {header:   'cid', len: 16, type: 'F'},
    {header: 'dofn1', len: 16, type: 'F'},
    {header: 'dofn2', len: 16, type: 'F'},
    ]
enddef

def s:Card5Set()
  s:card5 = [
    {header:   'vol', len: 16, type: 'F'},
    {header:  'iner', len: 16, type: 'F'},
    {header:  'cid1', len: 16, type: 'F'},
    {header: ' cid2', len: 16, type: 'F'},
    {header: 'dofns', len: 16, type: 'F'},
    ]
enddef

def s:Card6Set(intw: number)
  s:card6 = [
    {header: 'pid1', len: intw, type: 'I'},
    {header: 'pid2', len: intw, type: 'I'},
    ]
enddef

def s:Card7Set()
  s:card7 = [
    {header: 'wx1', len: 10, type: 'F'},
    {header: 'wy1', len: 10, type: 'F'},
    {header: 'wz1', len: 10, type: 'F'},
    {header: 'wx2', len: 10, type: 'F'},
    {header: 'wy2', len: 10, type: 'F'},
    {header: 'wz2', len: 10, type: 'F'},
    ]
enddef

def s:Card8Set()
  s:card8 = [
    {header: 'vx', len: 10, type: 'F'},
    {header: 'vy', len: 10, type: 'F'},
    {header: 'vz', len: 10, type: 'F'},
    ]
enddef

def s:Card9Set(intw: number)
  s:card9 = [
    {header: 'sn1', len: intw, type: 'I'},
    {header: 'sn2', len: intw, type: 'I'},
    ]
enddef

def s:Card10Set(intw: number)
  s:card10 = [
    {header: 'mn', len: intw, type: 'I'},
    ]
enddef

"-------------------------------------------------------------------------------

def s:CardComment()
  var card = [
    {header: 'comment', len: 80, type: 'C'},
    ]
  add(s:layout, card)
enddef

def s:Card1()
  add(s:layout, s:card1)
enddef

def s:Card2()
  add(s:layout, s:card2)
enddef

def s:Card3()
  add(s:layout, s:card3)
enddef

def s:Card4()
  add(s:layout, s:card4)
enddef

def s:Card5()
  add(s:layout, s:card5)
enddef

def s:Card6()
  add(s:layout, s:card6)
enddef

def s:Card7()
  add(s:layout, s:card7)
enddef

def s:Card8()
  add(s:layout, s:card8)
enddef

def s:Card9()
  add(s:layout, s:card9)
enddef

def s:Card10()
  add(s:layout, s:card10)
enddef

"-------------------------------------EOF---------------------------------------
