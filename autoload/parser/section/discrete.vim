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

function! parser#section#discrete#Section() dict

  "-----------------------------------------------------------------------------
  " Class:
  "   Represent *SECTION_DISCRETE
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
  " set layout base on keyword options
  let s:cards = []
  if self.name =~? 'TITLE'
    call insert(s:cards, function('s:CardTitle'), 0)
  endif
  let s:cards += [function('s:Card1')]
  let s:cards += [function('s:Card2')]
  let inst_cards = s:cards->copy()

  "-----------------------------------------------------------------------------
  " main loop over datalines
  let insts = []
  let s:inst = self->copy()
  let dlnr = 0 " dataline number
  for i in range(1, self.lines->len()-1)
    if self.lines[i][0] == '$'
      call s:CardComment(self.lines[i])
    else
      call call(s:cards[dlnr], [[self.lines[i], self.FIRST+i, dlnr]])
      " BLOCK END ----------------------------------------------------------------
      if dlnr == s:cards->len()-1 " last function in the list
        let s:inst.lines = s:lines
        let s:inst.layout = s:layout 
        " new section instance added
        call add(insts, s:inst->copy())
        " reset
        let dlnr = 0
        let s:lines = [self.name]
        let s:layout = [s:layout[0]]
        let s:cards = inst_cards->copy()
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
  let s:lines += [a:line] 
  let s:layout += [[
    \ #{header:'comment', len:80, type:'C'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

function s:CardTitle(args)
  let line = a:args[0]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header:'title', len:80, type:'C'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]

  let s:local.title = line->trim()
endfunction

function s:Card1(args)
  let line = a:args[0]
  let lnum = a:args[1]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header: 'secid', len:10, type:'I'},
    \ #{header:   'dro', len:10, type:'I'},
    \ #{header:    'kd', len:10, type:'F'},
    \ #{header:    'v0', len:10, type:'F'},
    \ #{header:    'cl', len:10, type:'F'},
    \ #{header:    'fd', len:10, type:'F'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]

  let layout = s:LAYOUT[-1]->copy()->map({_,i->i.len})
  let col = line->s:Split(layout)
  let s:inst.id = col[0]->str2nr()
  let s:inst.title = s:local->has_key('title') ? s:local.title : ''
  let s:inst.lnum = lnum
endfunction

function s:Card2(args)
  let line = a:args[0]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header: 'cdl', len:10, type:'F'},
    \ #{header: 'tdl', len:10, type:'F'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

"-------------------------------------EOF---------------------------------------
