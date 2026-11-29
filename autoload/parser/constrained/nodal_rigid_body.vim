"-------------------------------------BOF---------------------------------------
"
" Vim filetype plugin file
"
" Language:     VIM Script
" Filetype:     LS-Dyna FE solver input file
" Maintainer:   Bartosz Gradzik <bartosz.gradzik@hotmail.com>
" Last Change:  02.11.2022
"
"-------------------------------------------------------------------------------

let s:Split = function('lsdyna_common#Split')

"-------------------------------------------------------------------------------
"    CLASS
"-------------------------------------------------------------------------------

function! parser#constrained#nodal_rigid_body#Constrained() dict

  "-----------------------------------------------------------------------------
  " Class:
  "   Represent *CONSTRAINED_RIGID_BODY keyword object.
  "-----------------------------------------------------------------------------

  "-----------------------------------------------------------------------------
  " get rid of members/mehods you do not want to inherit
  call filter(self, 'v:key[0] != "_"')

  "-----------------------------------------------------------------------------
  " members
  let datalines  = self.Datalines()
  let self.id    = str2nr(datalines[1][:9])
  let self.title = self.name =~? '_TITLE' ? trim(datalines[1])  : ''

  "-----------------------------------------------------------------------------
  " methods
  let self.Layout = function('s:Layout')

  return [self]

endfunction

"-------------------------------------------------------------------------------
"    METHODS
"-------------------------------------------------------------------------------

function! s:Layout(self)

  "-----------------------------------------------------------------------------
  " cards layout

  let s:cards = []
  if a:self.name =~? '_TITLE'
    let s:cards += [function('s:CardTitle')]
  endif
  let s:cards += [function('s:Card1')]
  if a:self.name  =~? '_SPC'
    let s:cards += [function('s:Card2')]
  endif
  if a:self.name =~? '_INERTIA'
    let s:cards += [function('s:Card3')]
    let s:cards += [function('s:Card4')]
    let s:cards += [function('s:Card5')]
  endif

  "-----------------------------------------------------------------------------
  " line layout

  let s:layout = []
  let s:layout += [[
    \ #{header:'kwname', len:80, type:'C'}
    \ ]]

  let dlnr = 0
  for i in range(1, a:self.lines->len()-1)
    if a:self.lines[i][0] == '$'
      call s:CardComment()
    else
      call call(s:cards->get(dlnr, function('s:CardUnknown')), [[dlnr, a:self.lines[i]]])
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

function s:CardUnknown(args)
  let s:layout += [[
    \ #{header:'col1', len:10, type:'F'},
    \ #{header:'col2', len:10, type:'F'},
    \ #{header:'col3', len:10, type:'F'},
    \ #{header:'col4', len:10, type:'F'},
    \ #{header:'col5', len:10, type:'F'},
    \ #{header:'col6', len:10, type:'F'},
    \ #{header:'col7', len:10, type:'F'},
    \ #{header:'col8', len:10, type:'F'},
    \ ]]
endfunction

function s:CardTitle(args)
  let s:layout += [[
    \ #{header: 'title', len:80, type:'C'},
    \ ]]
endfunction

function s:Card1(args)
  let s:layout += [[
    \ #{header:    'pid', len:10, type:'I'},
    \ #{header:    'cid', len:10, type:'I'},
    \ #{header:   'nsid', len:10, type:'I'},
    \ #{header:  'pnode', len:10, type:'I'},
    \ #{header:   'iprt', len:10, type:'I'},
    \ #{header: 'drflag', len:10, type:'I'},
    \ #{header: 'rrflag', len:10, type:'I'},
    \ ]]
endfunction

function s:Card2(args)
  let s:layout += [[
    \ #{header:  'cmo', len:10, type:'F'},
    \ #{header: 'con1', len:10, type:'I'},
    \ #{header: 'con2', len:10, type:'I'},
    \ ]]
endfunction

function s:Card3(args)
  let pos  = a:args[0]  
  let line = a:args[1]

  let s:layout += [[
    \ #{header:     'xc', len:10, type:'F'},
    \ #{header:     'yc', len:10, type:'F'},
    \ #{header:     'zc', len:10, type:'F'},
    \ #{header:     'tm', len:10, type:'F'},
    \ #{header:   'ircs', len:10, type:'I'},
    \ #{header: 'nodeid', len:10, type:'I'},
    \ ]]

  "let lens = s:layout[-1]->copy()->map({_,i->i.len})
  let cols = line->Split([10, 10, 10, 10, 10, 10])
  let ircs = cols[4]->str2nr()
  if ircs == 1
    call insert(s:cards, function('s:Card6'), pos+3)
  endif
endfunction

function s:Card4(args)
  let s:layout += [[
    \ #{header:'ixx', len:10, type:'F'},
    \ #{header:'ixy', len:10, type:'F'},
    \ #{header:'ixz', len:10, type:'F'},
    \ #{header:'iyy', len:10, type:'F'},
    \ #{header:'iyz', len:10, type:'F'},
    \ #{header:'izz', len:10, type:'F'},
    \ ]]
endfunction

function s:Card5(args)
  let s:layout += [[
    \ #{header: 'vtx', len:10, type:'F'},
    \ #{header: 'vty', len:10, type:'F'},
    \ #{header: 'vtz', len:10, type:'F'},
    \ #{header: 'vrx', len:10, type:'F'},
    \ #{header: 'vry', len:10, type:'F'},
    \ #{header: 'vrz', len:10, type:'F'},
    \ ]]
endfunction

function s:Card6(args)
  let s:layout += [[
    \ #{header:   'xl', len:10, type:'F'},
    \ #{header:   'yl', len:10, type:'F'},
    \ #{header:   'zl', len:10, type:'F'},
    \ #{header: 'xlip', len:10, type:'F'},
    \ #{header: 'ylip', len:10, type:'F'},
    \ #{header: 'zlip', len:10, type:'F'},
    \ #{header: 'cid2', len:10, type:'I'},
    \ ]]
endfunction

"-------------------------------------EOF---------------------------------------
