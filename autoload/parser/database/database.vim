"-------------------------------------BOF---------------------------------------
"
" Vim filetype plugin file
"
" Language:     VIM Script
" Filetype:     LS-Dyna FE solver input file
" Maintainer:   Bartosz Gradzik <bartosz.gradzik@hotmail.com>
" Last Change:  06.08.2022
"-------------------------------------------------------------------------------

"-------------------------------------------------------------------------------
"    CLASS
"-------------------------------------------------------------------------------

function! parser#database#database#Database() dict

  "-----------------------------------------------------------------------------
  " Class:
  "   Represent *DATABASE_ object.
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
"
function! s:Layout(...) dict

  "-----------------------------------------------------------------------------
  " Method:
  "   Set self.layout member.
  "-----------------------------------------------------------------------------

  let self.layout = [[
    \ #{header:'kwname', len:80, type:'C'}
    \ ]]
  for line in self.lines[1:]
    if line[0] == '$'
      let self.layout += [[
        \ #{header:'comment', len:80, type:'C'},
        \ ]]
    else
      let self.layout += [[
        \ #{header:      'dt', len:10, type:'F'},
        \ #{header:  'binary', len:10, type:'I'},
        \ #{header:    'lcur', len:10, type:'I'},
        \ #{header:   'ioopt', len:10, type:'I'},
        \ #{header: 'option1', len:10, type:'F'},
        \ #{header: 'option2', len:10, type:'I'},
        \ #{header: 'option3', len:10, type:'I'},
        \ #{header: 'option4', len:10, type:'I'},
        \ ]]
    endif 
  endfor

endfunction

"-------------------------------------EOF---------------------------------------
