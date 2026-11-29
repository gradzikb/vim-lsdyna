"-------------------------------------BOF---------------------------------------
"
" Vim filetype plugin file
"
" Language:     VIM Script
" Filetype:     LS-Dyna FE solver input file
" Maintainer:   Bartosz Gradzik <bartosz.gradzik@hotmail.com>
" Last Change:  23.10 2019
"-------------------------------------------------------------------------------

"-------------------------------------------------------------------------------
"    CLASS
"-------------------------------------------------------------------------------

function parser#node#node#Node() dict

  "-----------------------------------------------------------------------------
  " Class:
  "   Represent *NODE object.
  "-----------------------------------------------------------------------------

  "-----------------------------------------------------------------------------
  " class members
  let self.qftype = 'U'

  "-----------------------------------------------------------------------------
  " class methods

  let self.Layout  = function('s:Layout')
  let self.Nodes   = function('s:Nodes')
  let self.Replace = function('s:Replace')

  "-----------------------------------------------------------------------------

  " remove keyword constructors
  call filter(self, 'v:key[0] != "_"')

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

  # comment card
  var cardc = [
    {header: 'comment', len: 80, type: 'C'}
    ]
  # card1 
  var card1 = []
  if self.name =~?  '%\s*$'
    card1 = [
      {header: 'nid', len: 10, type: 'I'},
      {header:   'x', len: 16, type: 'F'},
      {header:   'y', len: 16, type: 'F'},
      {header:   'z', len: 16, type: 'F'},
      {header:  'tc', len: 10, type: 'I'},
      {header:  'rc', len: 10, type: 'I'},
      ]
  elseif self.name =~? '+\s*$'
    card1 = [
      {header: 'nid', len: 20, type: 'I'},
      {header:   'x', len: 20, type: 'F'},
      {header:   'y', len: 20, type: 'F'},
      {header:   'z', len: 20, type: 'F'},
      {header:  'tc', len: 20, type: 'I'},
      {header:  'rc', len: 20, type: 'I'},
      ]
  else
    card1 = [
      {header: 'nid', len:  8, type: 'I'},
      {header:   'x', len: 16, type: 'F'},
      {header:   'y', len: 16, type: 'F'},
      {header:   'z', len: 16, type: 'F'},
      {header:  'tc', len:  8, type: 'I'},
      {header:  'rc', len:  8, type: 'I'},
      ]
  endif

  #-----------------------------------------------------------------------------
  var layout = [[{header: 'kwname', len: 80, type: 'C'}]]
  for line in self.lines[1 : ]
    if line[0] == '$'
      add(layout, cardc)
    else
      add(layout, card1)
    endif 
  endfor

  self.layout = layout

enddef

"-------------------------------------------------------------------------------

function s:Nodes() dict

  "-----------------------------------------------------------------------------
  " Method:
  "   Return list of nodes id and coordinates.
  " Returns:
  "   Dict {'id':'[x, y, z, tc, rc]', ...}
  "-----------------------------------------------------------------------------

  let Split = function('lsdyna_common#Split')

  let nodes = {}
  for line in self.Datalines()[1:]
    let col = line->Split(self.cardf)
    let id = col[0]->str2nr()
    let  x = col[1]->str2float()
    let  y = col[2]->str2float()
    let  z = col[3]->str2float()
    let tc = col[4]
    let rc = col[5]
    let nodes[id] = [x, y, z, tc, rc]
  endfor

  return nodes

endfunction

"-------------------------------------------------------------------------------

function s:Replace(nodes, offset, ...) dict

  "-----------------------------------------------------------------------------
  " Method:
  "   Replace nodes in current node object.
  " Arguments:
  "   - nodes (dict)    : dictionary with new nodes in format as in self.Nodes()
  "   - offset (number) : offset used to compare nodes id
  "   - ...             : first (a:1) and last (a:2) node item to swap
  " Returns:
  "   - ncount (number) : number of replaced nodes
  "-----------------------------------------------------------------------------

  " set indexes for self.lines list on which I swap nodes
  if a:0 == 0
    " skip 1st item (it has kword name)
    let lstart = 1
    let lend   = len(self.lines)-1
  else
    " user selected range
    let lstart = a:1
    let lend   = a:2
  endif

  " node line format
  "let id = self.layout[1][0].len " id length
  "let cr = self.layout[1][1].len " x,y,z length
  let str_format   = ''
  let str_format ..= '%'..self.cardf[0]..'d'
  let str_format ..= '%'..self.cardf[1]..'.6f'
  let str_format ..= '%'..self.cardf[2]..'.6f'
  let str_format ..= '%'..self.cardf[3]..'.6f'
  let str_format ..= '%'..self.cardf[4]..'s'
  let str_format ..= '%'..self.cardf[5]..'s'

  let ncount = 0
  for i in range(lstart, lend)
    if self.lines[i][0] != '$'
      let id = str2nr(self.lines[i]->strpart(0,self.cardf[0]))-a:offset
      if has_key(a:nodes, id)
        let n = a:nodes[id]
        let self.lines[i] = printf(str_format, id+a:offset, n[0], n[1], n[2], n[3], n[4])->trim(' ',2)
        let ncount += 1
      endif
    endif
  endfor

  return ncount

endfunction

"-------------------------------------------------------------------------------

"-------------------------------------EOF---------------------------------------
