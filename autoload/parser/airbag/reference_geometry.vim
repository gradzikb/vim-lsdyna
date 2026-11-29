"-------------------------------------BOF---------------------------------------
"
" Vim filetype plugin file
"
" Language:     VIM Script
" Filetype:     LS-Dyna FE solver input file
" Maintainer:   Bartosz Gradzik <bartosz.gradzik@hotmail.com>
" Last Change:  23.10 2019
"
" History of change:
"
" v1.0.0
"   - initial version
"
"-------------------------------------------------------------------------------

"-------------------------------------------------------------------------------
"    CLASS
"-------------------------------------------------------------------------------

function! parser#airbag#reference_geometry#Airbag() dict

  "-----------------------------------------------------------------------------
  " Class:
  "   Represent *AIRBAG_REFERENCE_GEOMETRY object.
  "-----------------------------------------------------------------------------

  "-----------------------------------------------------------------------------
  " memebers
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

function! s:Layout(self)

  " integer field width
  let s:w = a:self.name =~? '%\s*$' ? 10 : 8

  let s:layout = [[
    \ #{header:'kwname', len:80, type:'C'}
    \ ]]
  "-----------------------------------------------------------------------------
  " set cards list
  let s:cards = []
  if a:self.name =~? '_ID'
    let s:cards += [function('s:CardId')]
  endif
  if a:self.name =~? '_BIRTH'
    let s:cards += [function('s:Card1')]
  endif
  let s:cards += [function('s:Card2')]
  "-----------------------------------------------------------------------------
  " main loop over datalines
  let dlnr = 0
  for i in range(1, a:self.lines->len()-1)
    if a:self.lines[i][0] == '$'
      call s:CardComment()
    else
      call call(s:cards->get(dlnr, function('s:Card2')), [])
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

function s:CardId()
  let s:layout += [[
    \ #{header:   'id', len:10, type:'I'},
    \ #{header:   'sx', len:10, type:'F'},
    \ #{header:   'sy', len:10, type:'F'},
    \ #{header:   'sz', len:10, type:'F'},
    \ #{header: 'nido', len:10, type:'I'},
    \ ]]
endfunction

function s:Card1()
  let s:layout += [[
    \ #{header: 'birth', len:10, type:'F'},
    \ ]]
endfunction

function s:Card2()
  let s:layout += [[
    \ #{header: 'nid', len:s:w, type:'I'},
    \ #{header:   'x', len:16, type:'F'},
    \ #{header:   'y', len:16, type:'F'},
    \ #{header:   'z', len:16, type:'F'},
    \ ]]
endfunction


"-------------------------------------EOF---------------------------------------
