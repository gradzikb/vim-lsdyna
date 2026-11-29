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

function! parser#control#shell#Control() dict

  "-----------------------------------------------------------------------------
  " Class:
  "   Represent *CONTROL_SHELL keyword object.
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
    \ #{header: 'wrpang', len:10, type:'F'},
    \ #{header:  'esort', len:10, type:'I'},
    \ #{header:  'irnxx', len:10, type:'I'},
    \ #{header: 'istupd', len:10, type:'I'},
    \ #{header: 'theory', len:10, type:'I'},
    \ #{header:    'bwc', len:10, type:'I'},
    \ #{header:  'miter', len:10, type:'I'},
    \ #{header:   'proj', len:10, type:'I'},
    \ ]]
endfunction

function s:Card2()
  let s:layout += [[
    \ #{header:'rotascl', len:10, type:'F'},
    \ #{header: 'intgrd', len:10, type:'I'},
    \ #{header: 'lamsht', len:10, type:'I'},
    \ #{header: 'cstyp6', len:10, type:'I'},
    \ #{header: 'thshel', len:10, type:'I'},
    \ ]]
endfunction

function s:Card3()
  let s:layout += [[
    \ #{header:  'pstupd', len:10, type:'I'},
    \ #{header: 'sidt4tu', len:10, type:'I'},
    \ #{header:   'cntco', len:10, type:'I'},
    \ #{header:  'itsflg', len:10, type:'I'},
    \ #{header:  'irquad', len:10, type:'I'},
    \ #{header:  'w-mode', len:10, type:'F'},
    \ #{header: 'stretch', len:10, type:'F'},
    \ #{header:    'icrq', len:10, type:'I'},
    \ ]]
endfunction

function s:Card4()
  let s:layout += [[
    \ #{header: 'nfail1', len:10, type:'I'},
    \ #{header: 'nfail4', len:10, type:'I'},
    \ #{header:'psnfail', len:10, type:'I'},
    \ #{header: 'keepcs', len:10, type:'I'},
    \ #{header:  'delfr', len:10, type:'I'},
    \ #{header:'drcpsid', len:10, type:'I'},
    \ #{header: 'drcprm', len:10, type:'F'},
    \ #{header:'intperr', len:10, type:'I'},
    \ ]]
endfunction

"-------------------------------------EOF---------------------------------------
