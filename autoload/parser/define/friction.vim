"-------------------------------------BOF---------------------------------------
"
" Vim filetype plugin file
"
" Language:     VIM Script
" Filetype:     LS-Dyna FE solver input file
" Maintainer:   Bartosz Gradzik <bartosz.gradzik@hotmail.com>
" Last Change:  07.08.2022
"-------------------------------------------------------------------------------

"-------------------------------------------------------------------------------
"    CLASS
"-------------------------------------------------------------------------------

function! parser#define#friction#Define() dict

  "-----------------------------------------------------------------------------
  " Class:
  "   Represent *DEFINE_FRICTION
  "-----------------------------------------------------------------------------

  let datalines = self.Datalines()

  "-----------------------------------------------------------------------------
  " members
  let self.id    = self.name =~? 'TITLE' ? str2nr(datalines[2][:9]) : str2nr(datalines[1][:9])
  let self.title = self.name =~? 'TITLE' ? trim(datalines[1])       : ''

  "-----------------------------------------------------------------------------
  " methods
  let self.Layout  = function('s:Layout')

  "-----------------------------------------------------------------------------
  " get rid of members/methods you do not want to inherit
  call filter(self, 'v:key[0] != "_"')

  return [self]

endfunction

"-------------------------------------------------------------------------------
"    METHODS
"-------------------------------------------------------------------------------

function! s:Layout(self) dict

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
  if a:self.name =~? '_TITLE'
    let s:cards += [function('s:CardTitle')]
  endif
  if a:self.name =~? '_ORIENTATION'
    let s:cards += [function('s:Card1ori')]
  elseif a:self.name =~? '_SCALING'
    let s:cards += [function('s:Card1scl')]
  else
    let s:cards += [function('s:Card1')]
    let s:cards += [function('s:Card2')]
  endif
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

function s:CardTitle()
  let s:layout += [[
    \ #{header: 'title', len:80, type:'C'},
    \ ]]
endfunction

function s:Card1()
  let s:layout += [[
    \ #{header:   'id', len:10, type:'I'},
    \ #{header: 'fs_d', len:10, type:'F'},
    \ #{header: 'fd_d', len:10, type:'F'},
    \ #{header: 'dc_d', len:10, type:'F'},
    \ #{header: 'vc_d', len:10, type:'F'},
    \ #{header:'icnep', len:10, type:'I'},
    \ ]]
endfunction

function s:Card2()
  let s:layout += [[
    \ #{header:  'pidi', len:10, type:'I'},
    \ #{header:  'pidj', len:10, type:'I'},
    \ #{header:  'fsij', len:10, type:'F'},
    \ #{header:  'fdij', len:10, type:'F'},
    \ #{header:  'dcij', len:10, type:'F'},
    \ #{header:  'vcij', len:10, type:'F'},
    \ #{header:'ptypei', len:10, type:'C'},
    \ #{header:'ptypej', len:10, type:'C'},
    \ ]]
endfunction

function s:Card1ori()
  let s:layout += [[
    \ #{header:   'pid', len:10, type:'I'},
    \ #{header:  'lcid', len:10, type:'I'},
    \ #{header: 'lcidp', len:10, type:'I'},
    \ #{header:    'v1', len:10, type:'F'},
    \ #{header:    'v2', len:10, type:'F'},
    \ #{header:    'v3', len:10, type:'F'},
    \ ]]
endfunction

function s:Card1scl()
  let s:layout += [[
    \ #{header:   'fsid', len:10, type:'I'},
    \ #{header:    'cid', len:10, type:'F'},
    \ #{header:   'psid', len:10, type:'F'},
    \ #{header: 'scalei', len:10, type:'F'},
    \ #{header: 'scaleo', len:10, type:'F'},
    \ ]]
endfunction

"-------------------------------------EOF---------------------------------------
