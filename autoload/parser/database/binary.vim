"-------------------------------------BOF---------------------------------------
"
" Vim filetype plugin file
"
" Language:     VIM Script
" Filetype:     LS-Dyna FE solver input file
" Maintainer:   Bartosz Gradzik <bartosz.gradzik@hotmail.com>
" Last Change:  06.08.2022
"
"-------------------------------------------------------------------------------

"-------------------------------------------------------------------------------
"    CLASS
"-------------------------------------------------------------------------------

function! parser#database#binary#Database() dict

  "-----------------------------------------------------------------------------
  " Class:
  "   Represent *DATABASE_BINARY
  "-----------------------------------------------------------------------------

  "-----------------------------------------------------------------------------
  " members
  let self.qftype = 'U'

  "-----------------------------------------------------------------------------
  " methods
  let self.Layout  = function('s:Layout')

  "-----------------------------------------------------------------------------
  " get rid of members/mehods you do not want to inherit
  call filter(self, 'v:key[0] != "_"')

  return [self]
 
endfunction

"-------------------------------------------------------------------------------
"    METHODS
"-------------------------------------------------------------------------------

function! s:Layout(...) dict

  "-----------------------------------------------------------------------------
  " Method:
  "   Set keyword layout.
  "-----------------------------------------------------------------------------

  let s:layout = [[
    \ #{header:'kwname', len:80, type:'C'}
    \ ]]
  "-----------------------------------------------------------------------------
  " set cards list
  let s:cards = []
  if self.name =~? '_FILE'
    let s:cards += [function('s:Card0')]
  endif
  let s:cards += [function('s:Card1')]
  if self.name =~? '_D3PLOT'
    let s:cards += [function('s:Card2')]
  endif
  "-----------------------------------------------------------------------------
  " main loop over datalines
  let dlnr = 0
  for i in range(1, self.lines->len()-1)
    if self.lines[i][0] == '$'
      call s:CardComment()
    else
      call call(s:cards->get(dlnr, function('s:CardUnknown')), [])
      let dlnr += 1
    endif
  endfor
  let self.layout = s:layout

endfunction

"-------------------------------------------------------------------------------
"    CARDS
"-------------------------------------------------------------------------------

function s:CardComment()
  let s:layout += [[
    \ #{header:'comment', len:80, type:'C'},
    \ ]]
endfunction

function s:CardUnknown()
  let s:layout += [[
    \ #{header:'col1', len:10, type:'C'},
    \ #{header:'col2', len:10, type:'C'},
    \ #{header:'col3', len:10, type:'C'},
    \ #{header:'col4', len:10, type:'C'},
    \ #{header:'col5', len:10, type:'C'},
    \ #{header:'col6', len:10, type:'C'},
    \ #{header:'col7', len:10, type:'C'},
    \ #{header:'col8', len:10, type:'C'},
    \ ]]
endfunction

function s:Card0()
  let s:layout += [[
    \ #{header: 'file', len:80, type:'C'},
    \ ]]
endfunction

function s:Card1()
  let s:layout += [[
    \ #{header: 'dt/cycl', len:10, type:'F'},
    \ #{header: 'lcdt/nr', len:10, type:'I'},
    \ #{header:    'beam', len:10, type:'I'},
    \ #{header:   'npltc', len:10, type:'I'},
    \ #{header:  'psetid', len:10, type:'I'},
    \ #{header:     'cid', len:10, type:'I'},
    \ ]]
endfunction

function s:Card2()
  let s:layout += [[
    \ #{header:  'ioopt', len:10, type:'I'},
    \ #{header:   'rate', len:10, type:'F'},
    \ #{header: 'cutoff', len:10, type:'F'},
    \ #{header: 'window', len:10, type:'F'},
    \ #{header:   'type', len:10, type:'I'},
    \ #{header:   'pset', len:10, type:'I'},
    \ ]]
endfunction

"-------------------------------------EOF---------------------------------------
