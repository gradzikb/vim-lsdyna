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

function! parser#control#solid#Control() dict

  "-----------------------------------------------------------------------------
  " Class:
  "   Represent *CONTROL_SOLID keyword object.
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

  " integer field width
  let s:w = a:self.name =~? '%\s*$' ? 10 : 8

  let s:layout = [[
    \ #{header:'kwname', len:80, type:'C'}
    \ ]]
  "-----------------------------------------------------------------------------
  " set cards list
  let s:cards = []
  let s:cards += [function('s:Card1')]
  let s:cards += [function('s:Card2')]
  let s:cards += [function('s:Card3')]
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
    \ #{header:   'esort', len:10, type:'I'},
    \ #{header:  'fmatrx', len:10, type:'I'},
    \ #{header: 'niptets', len:10, type:'I'},
    \ #{header:  'swlocl', len:10, type:'I'},
    \ #{header:  'psfail', len:10, type:'I'},
    \ #{header: 't10jtol', len:10, type:'F'},
    \ #{header:  'icohed', len:10, type:'I'},
    \ ]]
endfunction

function s:Card2()
  let s:layout += [[
    \ #{header: 'pm1', len:s:w, type:'I'},
    \ #{header: 'pm2', len:s:w, type:'I'},
    \ #{header: 'pm3', len:s:w, type:'I'},
    \ #{header: 'pm4', len:s:w, type:'I'},
    \ #{header: 'pm5', len:s:w, type:'I'},
    \ #{header: 'pm6', len:s:w, type:'I'},
    \ #{header: 'pm7', len:s:w, type:'I'},
    \ #{header: 'pm8', len:s:w, type:'I'},
    \ #{header: 'pm9', len:s:w, type:'I'},
    \ #{header:'pm10', len:s:w, type:'I'},
    \ ]]
endfunction

function s:Card3()
  let s:layout += [[
    \ #{header: 'tet13v', len:10, type:'I'},
    \ ]]
endfunction

"-------------------------------------EOF---------------------------------------
