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

function! parser#control#contact#Control() dict

  "-----------------------------------------------------------------------------
  " Class:
  "   Represent *CONTROL_CONTACT keyword object.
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
  let s:cards += [function('s:Card5')]
  let s:cards += [function('s:Card6')]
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
    \ #{header:'slsfac', len:10, type:'F'},
    \ #{header:'rwpnal', len:10, type:'F'},
    \ #{header:'islchk', len:10, type:'I'},
    \ #{header:'shlthk', len:10, type:'I'},
    \ #{header:'penopt', len:10, type:'I'},
    \ #{header:'thkchg', len:10, type:'I'},
    \ #{header: 'orien', len:10, type:'I'},
    \ #{header:'enmass', len:10, type:'I'},
    \ ]]
endfunction

function s:Card2()
  let s:layout += [[
    \ #{header: 'usrstr', len:10, type:'I'},
    \ #{header: 'usrfrc', len:10, type:'I'},
    \ #{header:  'nsbcs', len:10, type:'I'},
    \ #{header: 'interm', len:10, type:'I'},
    \ #{header:  'xpene', len:10, type:'F'},
    \ #{header:  'ssthk', len:10, type:'I'},
    \ #{header:   'ecdt', len:10, type:'I'},
    \ #{header:'tiedprj', len:10, type:'I'},
    \ ]]
endfunction

function s:Card3()
  let s:layout += [[
    \ #{header: 'sfric', len:10, type:'F'},
    \ #{header: 'dfric', len:10, type:'F'},
    \ #{header:   'edc', len:10, type:'F'},
    \ #{header:   'vfc', len:10, type:'F'},
    \ #{header:    'th', len:10, type:'F'},
    \ #{header: 'th_sf', len:10, type:'F'},
    \ #{header:'pen_sf', len:10, type:'F'},
    \ #{header: 'ptscl', len:10, type:'F'},
    \ ]]
endfunction

function s:Card4()
  let s:layout += [[
    \ #{header: 'ignore', len:10, type:'I'},
    \ #{header: 'frceng', len:10, type:'I'},
    \ #{header:'skiprwg', len:10, type:'I'},
    \ #{header: 'outseg', len:10, type:'I'},
    \ #{header: 'spotsp', len:10, type:'I'},
    \ #{header:'spotdel', len:10, type:'I'},
    \ #{header:'spothin', len:10, type:'F'},
    \ ]]
endfunction

function s:Card5()
  let s:layout += [[
    \ #{header:  'isym', len:10, type:'I'},
    \ #{header:'nserod', len:10, type:'I'},
    \ #{header:'rwgaps', len:10, type:'I'},
    \ #{header:'rwgdth', len:10, type:'F'},
    \ #{header: 'rwksf', len:10, type:'F'},
    \ #{header:  'icov', len:10, type:'I'},
    \ #{header:'swradf', len:10, type:'F'},
    \ #{header:'ithoff', len:10, type:'I'},
    \ ]]
endfunction

function s:Card6()
  let s:layout += [[
    \ #{header: 'shledg', len:10, type:'I'},
    \ #{header: 'pstiff', len:10, type:'I'},
    \ #{header: 'ithcnt', len:10, type:'I'},
    \ #{header: 'tdcnof', len:10, type:'I'},
    \ #{header:  'ftall', len:10, type:'I'},
    \ #{header:  'empty', len:10, type:'C'},
    \ #{header: 'shltrw', len:10, type:'F'},
    \ #{header: 'igactc', len:10, type:'I'},
    \ ]]
endfunction

"-------------------------------------EOF---------------------------------------
