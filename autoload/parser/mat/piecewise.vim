"-------------------------------------BOF---------------------------------------
"
" Vim filetype plugin file
"
" Language:     VIM Script
" Filetype:     LS-Dyna FE solver input file
" Maintainer:   Bartosz Gradzik <bartosz.gradzik@hotmail.com>
" Last Change:  21.10.2022
"
"-------------------------------------------------------------------------------

"-------------------------------------------------------------------------------
"    CLASS
"-------------------------------------------------------------------------------

function! parser#mat#piecewise#Mat() dict

  "-----------------------------------------------------------------------------
  " Constructor:
  "   Represent *MAT_PIECEWISE keyword object.
  "-----------------------------------------------------------------------------

  " members and methods starting with '_' will not be inherit
  call filter(self, 'v:key[0] != "_"')

  let datalines = self.Datalines()

  " members
  let self.id     = self.name =~? '_TITLE' ? str2nr(datalines[2][:9]) : str2nr(datalines[1][:9])
  let self.title  = self.name =~? '_TITLE' ? trim(datalines[1])       : ''

  " methods
  let self.Layout = function('s:Layout')

  return [self]

endfunction

"-------------------------------------------------------------------------------
"    METHODS
"-------------------------------------------------------------------------------

function! s:Layout(self)

  "-----------------------------------------------------------------------------
  " Methods:
  "  Set keyword layout.
  "-----------------------------------------------------------------------------

  let s:layout = []

  "-----------------------------------------------------------------------------
  " set cards list
  let s:cards = []
  let s:cards += [function('s:CardKeyword')]
  if a:self.name =~? '_TITLE'
    let s:cards += [function('s:CardTitle')]
  endif
  let s:cards += [function('s:Card1')]
  let s:cards += [function('s:Card2')]
  let s:cards += [function('s:Card3')]
  let s:cards += [function('s:Card4')]

  "-----------------------------------------------------------------------------
  " main loop over datalines
  let dlnr = 0
  for i in range(a:self.lines->len())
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

function s:CardKeyword()
  let s:layout += [[
    \ #{header:'kwname', len:80, type:'C'},
    \ ]]
endfunction

function s:CardComment()
  let s:layout += [[
    \ #{header:'comment', len:80, type:'C'},
    \ ]]
endfunction

function s:CardTitle()
  let s:layout += [[
    \ #{header:'title', len:80, type:'C'},
    \ ]]
endfunction

function s:CardUnknown()
  let s:layout += [[
    \ #{header: 'col1', len:10, type:'C'},
    \ #{header: 'col2', len:10, type:'C'},
    \ #{header: 'col3', len:10, type:'C'},
    \ #{header: 'col4', len:10, type:'C'},
    \ #{header: 'col5', len:10, type:'C'},
    \ #{header: 'col6', len:10, type:'C'},
    \ #{header: 'col7', len:10, type:'C'},
    \ #{header: 'col8', len:10, type:'C'},
    \ ]]
endfunction

function s:Card1()
  let s:layout += [[
    \ #{header:    'mid', len:10, type:'I'},
    \ #{header:     'ro', len:10, type:'F'},
    \ #{header:      'e', len:10, type:'F'},
    \ #{header:     'pr', len:10, type:'F'},
    \ #{header:   'sigy', len:10, type:'F'},
    \ #{header:   'etan', len:10, type:'F'},
    \ #{header:   'fail', len:10, type:'F'},
    \ #{header:   'tdel', len:10, type:'F'},
    \ ]]
endfunction

function s:Card2()
  let s:layout += [[
    \ #{header:      'c', len:10, type:'F'},
    \ #{header:      'p', len:10, type:'F'},
    \ #{header:   'lcss', len:10, type:'I'},
    \ #{header:   'lcsr', len:10, type:'I'},
    \ #{header:     'vp', len:10, type:'F'},
    \ ]]
endfunction

function s:Card3()
  let s:layout += [[
    \ #{header: 'eps1', len:10, type:'F'},
    \ #{header: 'eps2', len:10, type:'F'},
    \ #{header: 'eps3', len:10, type:'F'},
    \ #{header: 'eps4', len:10, type:'F'},
    \ #{header: 'eps5', len:10, type:'F'},
    \ #{header: 'eps6', len:10, type:'F'},
    \ #{header: 'eps7', len:10, type:'F'},
    \ #{header: 'eps8', len:10, type:'F'},
    \ ]]
endfunction

function s:Card4()
  let s:layout += [[
    \ #{header: 'es1', len:10, type:'F'},
    \ #{header: 'es2', len:10, type:'F'},
    \ #{header: 'es3', len:10, type:'F'},
    \ #{header: 'es4', len:10, type:'F'},
    \ #{header: 'es5', len:10, type:'F'},
    \ #{header: 'es6', len:10, type:'F'},
    \ #{header: 'es7', len:10, type:'F'},
    \ #{header: 'es8', len:10, type:'F'},
    \ ]]
endfunction

"-------------------------------------EOF---------------------------------------
