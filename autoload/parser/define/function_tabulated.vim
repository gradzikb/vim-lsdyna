"-------------------------------------BOF---------------------------------------
"
" Vim filetype plugin file
"
" Language:     VIM Script
" Filetype:     LS-Dyna FE solver input file
" Maintainer:   Bartosz Gradzik <bartosz.gradzik@hotmail.com>
" Last Change:  07.08.2022
"-------------------------------------------------------------------------------

let s:Split = function('lsdyna_common#Split')

"-------------------------------------------------------------------------------
"    CLASS
"-------------------------------------------------------------------------------

function! parser#define#function_tabulated#Define() dict

  "-----------------------------------------------------------------------------
  " Class:
  "   Represent *DEFINE_FUNCTION_TABULATED
  "-----------------------------------------------------------------------------

  let datalines = self.Datalines()

  "-----------------------------------------------------------------------------
  " members
  let self.id    = s:Split(datalines[1], [10, 70])[0]->str2nr()
  let self.title = s:Split(datalines[1], [10, 70])[1]->trim()

  "-----------------------------------------------------------------------------
  " methods
  let self.Layout = function('s:Layout')

  "-----------------------------------------------------------------------------
  " get rid of members/methods you do not want to inherit
  call filter(self, 'v:key[0] != "_"')

  return [self]

endfunction

"-------------------------------------------------------------------------------
"    METHODS
"-------------------------------------------------------------------------------

function! s:Layout(self)

  "-----------------------------------------------------------------------------
  " Method:
  "   Set self.layout.                            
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
  for i in range(1, a:self.lines->len()-1)
    if a:self.lines[i][0] == '$'
      call s:CardComment()
    else
      call call(s:cards->get(dlnr, function('s:Card3')), [])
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

function s:Card1()
  let s:layout += [[
      \ #{header:     'fid', len:10, type:'I'},
      \ #{header: 'heading', len:70, type:'C'},
    \ ]]
endfunction

function s:Card2()
  let s:layout += [[
      \ #{header: 'function', len:80, type:'C'},
    \ ]]
endfunction

function s:Card3()
  let s:layout += [[
      \ #{header: 'a1', len:20, type:'F'},
      \ #{header: 'o1', len:20, type:'F'},
    \ ]]
endfunction

"-------------------------------------EOF---------------------------------------
