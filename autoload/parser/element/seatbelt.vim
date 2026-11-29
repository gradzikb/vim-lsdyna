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

function parser#element#seatbelt#Seatbelt() dict

  "-----------------------------------------------------------------------------
  " Class:
  "   Represent *ELEMENT_SEATBELT object.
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
  if self.name =~? '_ACCELEROMETER' 
    add(s:cards, function('s:Card1acc'))
  elseif self.name =~? 'PRETENSIONER'
    add(s:cards, function('s:Card1pret'))
    add(s:cards, function('s:Card2pret'))
  elseif self.name =~? 'RETRACTOR'
    add(s:cards, function('s:Card1ret'))
    add(s:cards, function('s:Card2ret'))
  elseif self.name =~? 'SENSOR'
    add(s:cards, function('s:Card1sens'))
  elseif self.name =~? 'SLIPRING'
    add(s:cards, function('s:Card1slip'))
    add(s:cards, function('s:Card2slip'))
  else
    add(s:cards, function('s:Card1'))
  endif
  var base_cards = s:cards->copy()

  s:layout += [[{header: 'kwname', len: 80, type: 'C'}]]
  var dlnr = 0 # dataline counter
  for i in range(1, self.lines->len() - 1)
    # $ ------------------------------------------------------------------------
    if self.lines[i][0] == '$'
      s:CardComment()
    # CARD ---------------------------------------------------------------------
    else
      call(s:cards[dlnr], [intw, self.lines[i]])
      # if last line in block count block datalines from start
      if dlnr == s:cards->len() - 1
        dlnr = 0
        s:cards = base_cards
        continue
      endif
      dlnr += 1
    endif
  endfor

  self.layout = s:layout

enddef

"-------------------------------------------------------------------------------
"    Card functions
"-------------------------------------------------------------------------------

def s:CardComment()
  var card = [
    {header: 'comment', len: 80, type: 'C'},
    ]
  add(s:layout, card)
enddef

def s:Card1(intw: number, line: string)
  var card = [
    {header:   'eid', len: intw, type: 'I'},
    {header:   'pid', len: intw, type: 'I'},
    {header:    'n1', len: intw, type: 'I'},
    {header:    'n2', len: intw, type: 'I'},
    {header: 'sbrid', len: intw, type: 'I'},
    {header:  'slen', len:    16, type: 'F'},
    {header:    'n3', len: intw, type: 'I'},
    {header:    'n4', len: intw, type: 'I'},
    ]
  add(s:layout, card)
enddef

def s:Card1acc(intw: number, line: string)
  var card = [
    {header: 'sbacid', len: 10, type: 'I'},
    {header:   'nid1', len: 10, type: 'I'},
    {header:   'nid2', len: 10, type: 'I'},
    {header:   'nid3', len: 10, type: 'I'},
    {header:  'igrav', len: 10, type: 'I'},
    {header: 'intopt', len: 10, type: 'I'},
    {header:   'mass', len: 10, type: 'F'},
    ]
  add(s:layout, card)
enddef

def s:Card1pret(intw: number, line: string)
  var card = [
    {header: 'sbprid', len: 10, type: 'I'},
    {header: 'sbprty', len: 10, type: 'I'},
    {header: 'sbsid1', len: 10, type: 'I'},
    {header: 'sbsid2', len: 10, type: 'I'},
    {header: 'sbsid3', len: 10, type: 'I'},
    {header: 'sbsid4', len: 10, type: 'I'},
    ]
  add(s:layout, card)
enddef

def s:Card2pret(intw: number, line: string)
  var card = [
    {header:  'sbrid', len: 10, type: 'I'},
    {header:   'time', len: 10, type: 'F'},
    {header: 'ptlcid', len: 10, type: 'I'},
    {header: 'lmtfrc', len: 10, type: 'F'},
    ]
  add(s:layout, card)
enddef

def s:Card1ret(intw: number, line: string)
  var card = [
    {header:  'sbrid', len: 10, type: 'I'},
    {header: 'sbrnid', len: 10, type: 'I'},
    {header:   'sbid', len: 10, type: 'I'},
    {header:   'sid1', len: 10, type: 'I'},
    {header:   'sid2', len: 10, type: 'I'},
    {header:   'sid3', len: 10, type: 'I'},
    {header:   'sid4', len: 10, type: 'I'},
    ]
  add(s:layout, card)
enddef

def s:Card2ret(intw: number, line: string)
  var card = [
    {header:  'tdel', len: 10, type: 'F'},
    {header:  'pull', len: 10, type: 'F'},
    {header: 'llcid', len: 10, type: 'I'},
    {header: 'ulcid', len: 10, type: 'I'},
    {header:  'lfed', len: 10, type: 'F'},
    ]
  add(s:layout, card)
enddef

def s:Card1sens(intw: number, line: string)
  var sbstyp = line[10 : 19]->str2nr()
  if sbstyp == 1
    add(s:cards, function('s:Card2sensSbstype1'))
  elseif sbstyp == 2
    add(s:cards, function('s:Card2sensSbstype2'))
  elseif sbstyp == 3
    add(s:cards, function('s:Card2sensSbstype3'))
  elseif sbstyp == 4
    add(s:cards, function('s:Card2sensSbstype4'))
  endif
  var card = [
    {header:  'sbsid', len: 10, type: 'I'},
    {header: 'sbstyp', len: 10, type: 'I'},
    {header:  'sbsfl', len: 10, type: 'I'},
    ]
  add(s:layout, card)
enddef

def s:Card2sensSbstype1(intw: number, line: string)
  var card = [
    {header:   'nid', len: 10, type: 'I'},
    {header:   'dof', len: 10, type: 'I'},
    {header:   'acc', len: 10, type: 'F'},
    {header: 'atime', len: 10, type: 'F'},
    ]
  add(s:layout, card)
enddef

def s:Card2sensSbstype2(intw: number, line: string)
  var card = [
    {header:  'sbrid', len: 10, type: 'I'},
    {header: 'pulrat', len: 10, type: 'F'},
    {header: 'pultim', len: 10, type: 'F'},
    ]
  add(s:layout, card)
enddef

def s:Card2sensSbstype3(intw: number, line: string)
  var card = [
    {header: 'time', len: 10, type: 'F'},
    ]
  add(s:layout, card)
enddef

def s:Card2sensSbstype4(intw: number, line: string)
  var card = [
    {header: 'nid1', len: 10, type: 'I'},
    {header: 'nid2', len: 10, type: 'I'},
    {header:  'dmx', len: 10, type: 'F'},
    {header:  'dmn', len: 10, type: 'F'},
    ]
  add(s:layout, card)
enddef

def s:Card1slip(intw: number, line: string)
  var card = [
    {header: 'sbsrid', len: 10, type: 'I'},
    {header:  'sbid1', len: 10, type: 'I'},
    {header:  'sbid2', len: 10, type: 'I'},
    {header:     'fc', len: 10, type: 'F'},
    {header: 'sbrnid', len: 10, type: 'I'},
    {header:  'ltime', len: 10, type: 'F'},
    {header:    'fcs', len: 10, type: 'F'},
    {header:   'onid', len: 10, type: 'I'},
    ]
  add(s:layout, card)
enddef

def s:Card2slip(intw: number, line: string)
  var card = [
    {header:      'k', len: 10, type: 'F'},
    {header: 'funcid', len: 10, type: 'I'},
    {header: 'direct', len: 10, type: 'I'},
    {header:     'dc', len: 10, type: 'F'},
    {header:  'empty', len: 10, type: 'C'},
    {header: 'lcnffd', len: 10, type: 'I'},
    {header: 'lcnffs', len: 10, type: 'I'},
    ]
  add(s:layout, card)
enddef

"-------------------------------------EOF---------------------------------------
