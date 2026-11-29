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

function! parser#define#transformation#Define() dict

  "-----------------------------------------------------------------------------
  " Class:
  "   Represent *DEFINE_TRANSFORMATION
  "-----------------------------------------------------------------------------

  let datalines = self.Datalines()

  "-----------------------------------------------------------------------------
  " members
  let self.id    = self.name =~? 'TITLE' ? str2nr(datalines[2][:9]) : str2nr(datalines[1][:9])
  let self.title = self.name =~? 'TITLE' ? trim(datalines[1])       : ''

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
  if a:self.name =~? '_TITLE'
    let s:cards += [function('s:CardTitle')]
  endif
  let s:cards += [function('s:Card1')]
  let s:cards += [function('s:Card2')]
  "-----------------------------------------------------------------------------
  " main loop over datalines
  let dlnr = 0
  for i in range(1, a:self.lines->len()-1)
    if a:self.lines[i][0] == '$'
      call s:CardComment()
    else
      call call(s:cards->get(dlnr, function('s:Card2')), [[a:self.lines[i]]])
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

function s:CardTitle(args)
  let s:layout += [[
    \ #{header: 'title', len:80, type:'C'},
    \ ]]
endfunction

function s:Card1(args)
  let s:layout += [[
      \ #{header: 'tranid', len:10, type:'I'},
    \ ]]
endfunction

function s:Card2(args)
    let col = a:args[0]->s:Split([10])
    let option = col[0]->trim()
    if option ==? 'MIRROR'
      let s:layout += [[
        \ #{header:'option', len:10, type:'C'},
        \ #{header:    't1', len:10, type:'F'},
        \ #{header:    't2', len:10, type:'F'},
        \ #{header:    't3', len:10, type:'F'},
        \ #{header:    'h4', len:10, type:'F'},
        \ #{header:    'h5', len:10, type:'F'},
        \ #{header:    'h6', len:10, type:'F'},
        \ #{header:    'a7', len:10, type:'F'},
        \ ]]
    elseif option ==? 'SCALE'
      let s:layout += [[
        \ #{header:'option', len:10, type:'C'},
        \ #{header:     'x', len:10, type:'F'},
        \ #{header:     'y', len:10, type:'F'},
        \ #{header:     'z', len:10, type:'F'},
        \ ]]
    elseif option ==? 'ROTATE'
      let s:layout += [[
        \ #{header:'option', len:10, type:'C'},
        \ #{header: 'vx/p1', len:10, type:'F'},
        \ #{header: 'vy/p2', len:10, type:'F'},
        \ #{header:'vz/ang', len:10, type:'F'},
        \ #{header:    'px', len:10, type:'F'},
        \ #{header:    'py', len:10, type:'F'},
        \ #{header:    'pz', len:10, type:'F'},
        \ #{header:   'ang', len:10, type:'F'},
        \ ]]
    elseif option ==? 'ROTATE3NA'
      let s:layout += [[
        \ #{header:'option', len:10, type:'C'},
        \ #{header: 'n1v', len:10, type:'F'},
        \ #{header: 'n2v', len:10, type:'F'},
        \ #{header: 'n3b', len:10, type:'F'},
        \ #{header: 'ang', len:10, type:'F'},
        \ ]]
    elseif option ==? 'TRANSL'
      let s:layout += [[
        \ #{header:'option', len:10, type:'C'},
        \ #{header:     'x', len:10, type:'F'},
        \ #{header:     'y', len:10, type:'F'},
        \ #{header:     'z', len:10, type:'F'},
        \ ]]
    elseif option ==? 'TRANSL2ND'
      let s:layout += [[
        \ #{header:'option', len:10, type:'C'},
        \ #{header:    'n1', len:10, type:'F'},
        \ #{header:    'n2', len:10, type:'F'},
        \ #{header:  'dist', len:10, type:'F'},
        \ ]]
    elseif option ==? 'POINT'
      let s:layout += [[
        \ #{header:'option', len:10, type:'C'},
        \ #{header:    'id', len:10, type:'I'},
        \ #{header:     'x', len:10, type:'F'},
        \ #{header:     'y', len:10, type:'F'},
        \ #{header:     'z', len:10, type:'F'},
        \ ]]
    elseif option ==? 'POS6P'
      let s:layout += [[
        \ #{header:'option', len:10, type:'C'},
        \ #{header:    'p1', len:10, type:'I'},
        \ #{header:    'p2', len:10, type:'I'},
        \ #{header:    'p3', len:10, type:'I'},
        \ #{header:    'p4', len:10, type:'I'},
        \ #{header:    'p5', len:10, type:'I'},
        \ #{header:    'p6', len:10, type:'I'},
        \ ]]
    elseif option ==? 'POS6N'
      let s:layout += [[
        \ #{header:'option', len:10, type:'C'},
        \ #{header:    'n1', len:10, type:'I'},
        \ #{header:    'n2', len:10, type:'I'},
        \ #{header:    'n3', len:10, type:'I'},
        \ #{header:    'n4', len:10, type:'I'},
        \ #{header:    'n5', len:10, type:'I'},
        \ #{header:    'n6', len:10, type:'I'},
        \ ]]
    endif

endfunction

"-------------------------------------EOF---------------------------------------
