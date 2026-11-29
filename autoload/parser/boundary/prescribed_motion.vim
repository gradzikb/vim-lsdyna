"-------------------------------------BOF---------------------------------------
"
" Vim filetype plugin file
"
" Language:     VIM Script
" Filetype:     LS-Dyna FE solver input file
" Maintainer:   Bartosz Gradzik <bartosz.gradzik@hotmail.com>
" Last Change:  23.07.2022
"
"-------------------------------------------------------------------------------

let s:Split = function('lsdyna_common#Split')

"-------------------------------------------------------------------------------
"    CLASS
"-------------------------------------------------------------------------------

function! parser#boundary#prescribed_motion#Boundary() dict

  "-----------------------------------------------------------------------------
  " Class:
  "   Represent *BOUNDARY_PRESCRIBED_MOTION
  "-----------------------------------------------------------------------------

  " get rid stuff I do not want to inherit
  call filter(self, 'v:key[0] != "_"')

  "-----------------------------------------------------------------------------

  let s:local = {} " local dict used to exchange data between functions
  let s:lines = [self.name]

  let s:layout = [[
      \ #{header:'kwname', len:80, type:'C'}
    \ ]]
  let s:LAYOUT = [s:layout[-1]]

  "-----------------------------------------------------------------------------
  " main loop over datalines
  let s:cards = []
  if self.name =~? '_ID'
    let s:cards += [function('s:CardId')]
  endif
  let s:cards += [function('s:Card1')]
  if self.name =~? '_SET_BOX'
    let s:cards += [function('s:Card2')]
    let s:card2 = v:true
  endif
  if self.name =~? '_SET_LINE'
    let s:cards += [function('s:Card4')]
  endif
  if self.name =~? '_BNDOUT2DYNAIN'
    let s:cards += [function('s:Card5')]
  endif
  let inst_cards = s:cards->copy()

  "-----------------------------------------------------------------------------
  " main loop over datalines
  let insts = [] " list to collect keyword instances
  let s:inst = self->copy()
  let dlnr = 0 " dataline number
  for i in range(1, self.lines->len()-1)

    if self.lines[i][0] == '$'
      call s:CardComment()
    else
      call call(s:cards->get(dlnr, function('s:CardUnknown')), [[dlnr, self.lines[i], self.FIRST+i]])
      " BLOCK END ----------------------------------------------------------------
      if dlnr == s:cards->len()-1 " last function in the list
        let s:inst.lines = s:lines
        let s:inst.layout = s:layout 
        " new instance added
        call add(insts, s:inst->copy())
        " reset for new instance
        let dlnr = 0
        let s:lines = [self.name]
        let s:layout = [s:layout[0]]
        let s:cards = inst_cards
      else
        " next dataline
        let dlnr += 1
      endif
    endif
  
  endfor

  "-----------------------------------------------------------------------------
  let self.layout = s:LAYOUT
  let self.len    = insts->len()
 
  return insts

endfunction

"-------------------------------------------------------------------------------
"    Card functions
"-------------------------------------------------------------------------------

function s:CardComment()
  let s:layout += [[
    \ #{header:'comment', len:80, type:'C'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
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

function s:CardId(args)
  "let pos = a:args[0]
  let line = a:args[1]
  "let lnum = a:args[2]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header:     'id', len:10, type:'I'},
    \ #{header:'heading', len:70, type:'C'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]

  let layout = s:LAYOUT[-1]->copy()->map({_,i->i.len})
  let col = line->s:Split(layout)
  let s:local.id = col[0]
  let s:local.title = col[1]
endfunction

function s:Card1(args)
  let pos = a:args[0]
  let line = a:args[1]
  let lnum = a:args[2]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header: 'typeid', len:10, type:'I'},
    \ #{header:    'dof', len:10, type:'I'},
    \ #{header:    'vad', len:10, type:'I'},
    \ #{header:   'lcid', len:10, type:'I'},
    \ #{header:     'sf', len:10, type:'F'},
    \ #{header:    'vid', len:10, type:'I'},
    \ #{header:  'death', len:10, type:'F'},
    \ #{header:  'birth', len:10, type:'F'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]

  let layout = s:LAYOUT[-1]->copy()->map({_,i->i.len})
  let col = line->s:Split(layout)
  let s:inst.id = get(s:local, 'id', col[0])->str2nr()
  let s:inst.title = get(s:local, 'title', '')->trim()
  let s:inst.lnum = lnum
  let dof = col[1]->str2nr()
  let vad = col[2]->str2nr()
  if (dof==9||dof==10||dof==11) || abs(vad)==4
    "let s:cards += [function('s:Card3')]
    call insert(s:cards, function('s:Card3'), s:card2 ? pos+2 : pos+1)
  endif
endfunction

function s:Card2(args)
  "let pos = a:args[0]
  let line = a:args[1]
  "let lnum = a:args[2]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header:   'boxid', len:10, type:'I'},
    \ #{header: 'toffset', len:10, type:'I'},
    \ #{header:  'lcbchk', len:10, type:'I'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

function s:Card3(args)
  "let pos = a:args[0]
  let line = a:args[1]
  "let lnum = a:args[2]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header: 'offset1', len:10, type:'F'},
    \ #{header: 'offset2', len:10, type:'F'},
    \ #{header:     'mrb', len:10, type:'I'},
    \ #{header:   'node1', len:10, type:'I'},
    \ #{header:   'node2', len:10, type:'I'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

function s:Card4(args)
  "let pos = a:args[0]
  let line = a:args[1]
  "let lnum = a:args[2]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header: 'nbeg', len:10, type:'I'},
    \ #{header: 'nend', len:10, type:'I'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

function s:Card5(args)
  "let pos = a:args[0]
  let line = a:args[1]
  "let lnum = a:args[2]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header: 'prmr', len:10, type:'I'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

"-------------------------------------EOF---------------------------------------
