"-------------------------------------BOF---------------------------------------
"
" Vim filetype plugin file
"
" Language:     VIM Script
" Filetype:     LS-Dyna FE solver input file
" Maintainer:   Bartosz Gradzik <bartosz.gradzik@hotmail.com>
" Last Change:  07.08.2022
"
"-------------------------------------------------------------------------------

let s:Split = function('lsdyna_common#Split')

"-------------------------------------------------------------------------------
"    CLASS
"-------------------------------------------------------------------------------

function! parser#part#duplicate#Part() dict

  "-----------------------------------------------------------------------------
  " Class:
  "   Represent *PART_DUPLICATE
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
  " set cards
  let s:cards = []
  if self.name =~? '_NULL_OVERLAY'
    let s:cards += [function('s:Card1b')]
  else
    let s:cards += [function('s:Card1a')]
  endif
  let inst_cards = s:cards->copy() 

  "-----------------------------------------------------------------------------
  " main loop over datalines
  let insts = [] " list to collect keyword instances
  let s:inst = self->copy()
  let dlnr = 0 " dataline number
  for i in range(1, self.lines->len()-1)
    if self.lines[i][0] == '$'
      call s:CardComment(self.lines[i])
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

function s:CardComment(line)
  let s:lines += [s:line] 
  let s:layout += [[
    \ #{header:'comment', len:80, type:'C'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

function s:CardUnknown(args)
  let s:lines += [a:args[1]] 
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

function s:Card1a(args)
  "let pos = a:args[0]
  let line = a:args[1]
  let lnum = a:args[2]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header:   'ptype', len:10, type:'C'},
    \ #{header:  'typeid', len:10, type:'I'},
    \ #{header:  'idpoff', len:10, type:'I'},
    \ #{header:  'ideoff', len:10, type:'I'},
    \ #{header:  'idnoff', len:10, type:'I'},
    \ #{header:  'tranid', len:10, type:'I'},
    \ #{header:   'boxid', len:10, type:'I'},
    \ #{header:    'zmin', len:10, type:'F'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]

  let layout = s:LAYOUT[-1]->copy()->map({_,i->i.len})
  let col = line->s:Split(layout)
  let s:inst.id = col[1]->str2nr()
  let s:inst.title = ''
  let s:inst.lnum = lnum
endfunction

function s:Card1b(args)
  "let pos = a:args[0]
  let line = a:args[1]
  let lnum = a:args[2]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header:   'ptype', len:10, type:'C'},
    \ #{header:  'typeid', len:10, type:'I'},
    \ #{header:  'idpoff', len:10, type:'I'},
    \ #{header:  'ideoff', len:10, type:'I'},
    \ #{header: 'density', len:10, type:'F'},
    \ #{header:       'e', len:10, type:'F'},
    \ #{header:      'pr', len:10, type:'F'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]

  let layout = s:LAYOUT[-1]->copy()->map({_,i->i.len})
  let col = line->s:Split(layout)
  let s:inst.id = col[1]->str2nr()
  let s:inst.title = ''
  let s:inst.lnum = lnum
endfunction
"-------------------------------------EOF---------------------------------------
