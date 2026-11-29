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

function! parser#contact#guided_cable#Contact() dict

  "-----------------------------------------------------------------------------
  " Class:
  "   Represent *CONTACT_ keyword object.
  "-----------------------------------------------------------------------------

  " members and methods starting with '_' will not be inherit
  call filter(self, 'v:key[0] != "_"')

  " local variables
  let datalines  = self.Datalines()

  " child class memebrs
  let self.id     = self.name =~? '_ID' ? str2nr(datalines[1][:9]) : 0
  let self.title  = self.name =~? '_ID' ? trim(datalines[1][10:])  : ''
  let self.len    = 1
  let self.Layout = function('s:Layout')

  return [self]

endfunction

"-------------------------------------------------------------------------------
"    METHODS
"-------------------------------------------------------------------------------

function! s:Layout(...) dict

  let s:layout = [[
    \ #{header:'kwname', len:80, type:'C'}
    \ ]]
  "-----------------------------------------------------------------------------
  " set cards list
  let s:cards = []
  if self.name =~? '_ID'
    let s:cards += [function('s:CardID')]
  endif
  let s:cards += [function('s:Card1')]
  "-----------------------------------------------------------------------------
  " main loop over datalines
  let dlnr = 0 " dataline number
  for i in range(1, self.lines->len()-1)
    if self.lines[i][0] == '$'
      call s:CardComment()
    else
      call call(s:cards[dlnr], [])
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

function s:CardID()
  let s:layout += [[
    \ #{header:     'cid', len:10, type:'C'},
    \ #{header: 'heading', len:70, type:'C'},
    \ ]]
endfunction

function s:Card1()
  let s:layout += [[
    \ #{header:  'nsid', len:10, type:'I'},
    \ #{header:   'pid', len:10, type:'I'},
    \ #{header:  'soft', len:10, type:'I'},
    \ #{header: 'ssfac', len:10, type:'F'},
    \ #{header:  'fric', len:10, type:'F'},
    \ ]]
endfunction

"-------------------------------------EOF---------------------------------------
