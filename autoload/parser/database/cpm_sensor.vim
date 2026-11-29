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

function! parser#database#cpm_sensor#Database() dict

  "-----------------------------------------------------------------------------
  " Class:
  "   Represent *DATABASE_CPM_SENSOR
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
  let s:cards += [function('s:Card1')]
  let s:cards += [function('s:Card2')]
  "-----------------------------------------------------------------------------
  " main loop over datalines
  let dlnr = 0
  for i in range(1, self.lines->len()-1)
    if self.lines[i][0] == '$'
      call s:CardComment()
    else
      call call(s:cards->get(dlnr, function('s:Card2')), [])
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

function s:Card1()
  let s:layout += [[
    \ #{header:     'dt', len:10, type:'F'},
    \ #{header: 'binary', len:10, type:'I'},
    \ ]]
endfunction

function s:Card2()
  let s:layout += [[
    \ #{header:  'segid', len:10, type:'I'},
    \ #{header: 'offset', len:10, type:'F'},
    \ #{header:     'lx', len:10, type:'F'},
    \ #{header:     'ly', len:10, type:'F'},
    \ #{header:     'lz', len:10, type:'F'},
    \ ]]
endfunction

"-------------------------------------EOF---------------------------------------
