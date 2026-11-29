"-------------------------------------BOF---------------------------------------
"
" Vim filetype plugin file
"
" Language:     VIM Script
" Filetype:     LS-Dyna FE solver input file
" Maintainer:   Bartosz Gradzik <bartosz.gradzik@hotmail.com>
" Last Change:  04.08.2022
"-------------------------------------------------------------------------------

"-------------------------------------------------------------------------------
"    CLASS
"-------------------------------------------------------------------------------

function! parser#control#output#Control() dict

  "-----------------------------------------------------------------------------
  " Class:
  "   Represent *CONTROL_OUTPUT keyword object.
  "-----------------------------------------------------------------------------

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

function! s:Layout(self)

  let s:layout = [[
    \ #{header:'kwname', len:80, type:'C'}
    \ ]]
  "-----------------------------------------------------------------------------
  " set cards list
  let s:cards = []
  let s:cards += [function('s:Card1')]
  let s:cards += [function('s:Card2')]
  let s:cards += [function('s:Card3')]
  let s:cards += [function('s:Card4')]
  "-----------------------------------------------------------------------------
  " main loop over datalines
  let dlnr = 0
  for i in range(1, a:self.lines->len()-1)
    if a:self.lines[i][0] == '$'
      call s:CardComment()
    else
      call call(s:cards->get(dlnr, function('s:CardUnknown')), [])
      let dlnr += 1
    endif
  endfor
  let a:self.layout = s:layout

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

function s:Card1()
  let s:layout += [[
    \ #{header: 'npopt', len:10, type:'I'},
    \ #{header:'neecho', len:10, type:'I'},
    \ #{header:'nrefup', len:10, type:'I'},
    \ #{header:'iaccop', len:10, type:'I'},
    \ #{header: 'opifs', len:10, type:'F'},
    \ #{header:'ipnint', len:10, type:'I'},
    \ #{header:'ikedit', len:10, type:'I'},
    \ #{header:'iflush', len:10, type:'I'},
    \ ]]
endfunction

function s:Card2()
  let s:layout += [[
    \ #{header:  'iprtf', len:10, type:'I'},
    \ #{header: 'ierode', len:10, type:'I'},
    \ #{header:  'tet10', len:10, type:'I'},
    \ #{header: 'msgmax', len:10, type:'I'},
    \ #{header: 'ipcurv', len:10, type:'I'},
    \ #{header:   'gmdt', len:10, type:'F'},
    \ #{header:'ip1dblt', len:10, type:'I'},
    \ #{header:   'eocs', len:10, type:'I'},
    \ ]]
endfunction

function s:Card3()
  let s:layout += [[
    \ #{header:  'tolev', len:10, type:'I'},
    \ #{header: 'newleg', len:10, type:'I'},
    \ #{header: 'frfreq', len:10, type:'I'},
    \ #{header:  'minfo', len:10, type:'I'},
    \ #{header: 'solsig', len:10, type:'I'},
    \ #{header: 'msgflg', len:10, type:'I'},
    \ #{header: 'cdetol', len:10, type:'I'},
    \ ]]
endfunction

function s:Card4()
  let s:layout += [[
    \ #{header: 'phschng', len:10, type:'I'},
    \ ]]
endfunction

"-------------------------------------EOF---------------------------------------
