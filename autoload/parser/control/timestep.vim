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

function! parser#control#timestep#Control() dict

  "-----------------------------------------------------------------------------
  " Class:
  "   Represent *CONTROL_TIMESTEP keyword object.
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

function! s:Qf() dict

  "-----------------------------------------------------------------------------
  " Method:
  "   Convert contact object to quickfix item.
  "-----------------------------------------------------------------------------

    let qf = {}
    let qf.bufnr = self.bufnr
    let qf.lnum  = self.first
    let qf.type  = 'U'
    let qftext = copy(self)
    call filter(qftext, 'type(v:val) != v:t_func') 
    call remove(qftext, 'lines')
    call remove(qftext, 'layout')
    let qf.text  = string(qftext)

  return qf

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
    \ #{header:'dtinit', len:10, type:'F'},
    \ #{header:'tssfac', len:10, type:'F'},
    \ #{header:  'isdo', len:10, type:'I'},
    \ #{header:'tslimt', len:10, type:'F'},
    \ #{header: 'dt2ms', len:10, type:'F'},
    \ #{header:  'lctm', len:10, type:'I'},
    \ #{header: 'erode', len:10, type:'I'},
    \ #{header: 'ms1st', len:10, type:'I'},
    \ ]]
endfunction

function s:Card2()
  let s:layout += [[
    \ #{header: 'dt2msf', len:10, type:'F'},
    \ #{header:'dt2mslc', len:10, type:'I'},
    \ #{header:  'imscl', len:10, type:'I'},
    \ #{header:  'empty', len:10, type:'C'},
    \ #{header:  'empty', len:10, type:'C'},
    \ #{header:  'rmscl', len:10, type:'F'},
    \ ]]
endfunction

"-------------------------------------EOF---------------------------------------
