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

function! parser#section#solid#Section() dict

  "-----------------------------------------------------------------------------
  " Class:
  "   Represent *SECTION_SOLID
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
  if self.name =~? 'TITLE'
    let s:cards += [function('s:CardTitle')]
  endif
  let s:cards += [function('s:Card1')]
  if self.name =~? '_EFG'
    let s:cards += [function('s:Card2a1')]
    let s:cards += [function('s:Card2a2')]
  elseif self.name =~? '_SPG'
    let s:cards += [function('s:Card2b1')]
    let s:cards += [function('s:Card2b2')]
  endif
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
  let line  = a:args[0]
  let lnum  = a:args[1]
  let dlnum = a:args[2]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header:   'secid', len:10, type:'I'},
    \ #{header:  'elform', len:10, type:'I'},
    \ #{header:     'aet', len:10, type:'I'},
    \ #{header:   'empty', len:10, type:'C'},
    \ #{header:   'empty', len:10, type:'C'},
    \ #{header:   'empty', len:10, type:'C'},
    \ #{header:  'cohoff', len:10, type:'F'},
    \ #{header:   'empty', len:10, type:'C'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]

  let layout = s:LAYOUT[-1]->copy()->map({_,i->i.len})
  let col = line->s:Split(layout)
  let elform = col[1]->str2nr()
  if elform >= 101 && elform <= 105
    let s:cards += [function('s:Card3')]
  endif

  let s:inst.id = col[0]->str2nr()
  let s:inst.title = s:local->has_key('title') ? s:local.title : ''
  let s:inst.lnum = lnum
endfunction

function s:Card2a1(args)
  let line = a:args[0]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header:     'dx', len:10, type:'F'},
    \ #{header:     'dy', len:10, type:'F'},
    \ #{header:     'dz', len:10, type:'F'},
    \ #{header:'ispline', len:10, type:'I'},
    \ #{header:  'idila', len:10, type:'I'},
    \ #{header:   'iebt', len:10, type:'I'},
    \ #{header:   'idim', len:10, type:'I'},
    \ #{header: 'toldef', len:10, type:'I'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

function s:Card2a2(args)
  let line = a:args[0]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header:  'ips', len:10, type:'I'},
    \ #{header:'stime', len:10, type:'F'},
    \ #{header: 'iken', len:10, type:'I'},
    \ #{header:   'sf', len:10, type:'I'},
    \ #{header: 'cmid', len:10, type:'I'},
    \ #{header:  'ibr', len:10, type:'I'},
    \ #{header:   'ds', len:10, type:'F'},
    \ #{header: 'ecut', len:10, type:'F'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

function s:Card2b1(args)
  let line = a:args[0]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header:     'dx', len:10, type:'F'},
    \ #{header:     'dy', len:10, type:'F'},
    \ #{header:     'dz', len:10, type:'F'},
    \ #{header:'ispline', len:10, type:'I'},
    \ #{header: 'kernel', len:10, type:'I'},
    \ #{header: 'lscale', len:10, type:'I'},
    \ #{header: 'smstep', len:10, type:'I'},
    \ #{header: 'swtime', len:10, type:'I'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

function s:Card2b2(args)
  let line = a:args[0]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header:    'idam', len:10, type:'F'},
    \ #{header:     'fs', len:10, type:'F'},
    \ #{header:'stretch', len:10, type:'F'},
    \ #{header:    'itb', len:10, type:'I'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

function s:Card3(args)
  let line = a:args[0]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header:  'nip', len:10, type:'I'},
    \ #{header:'nxdof', len:10, type:'I'},
    \ #{header: 'ihgf', len:10, type:'I'},
    \ #{header: 'itaj', len:10, type:'I'},
    \ #{header:  'lmc', len:10, type:'I'},
    \ #{header: 'nhsv', len:10, type:'I'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]

  let layout = s:LAYOUT[-1]->copy()->map({_,i->i.len})
  let col = line->s:Split(layout)
  let nip = col[0]->str2nr()
  let lmc = col[4]->str2nr()
  for i in range(nip)
    let s:cards += [function('s:Card4')]
  endfor
  for i in range(ceil(lmc/8.0)->float2nr())
    let s:cards += [function('s:Card5')]
  endfor

endfunction

function s:Card4(args)
  let line = a:args[0]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header:   'xi', len:10, type:'F'},
    \ #{header:  'eta', len:10, type:'F'},
    \ #{header: 'zeta', len:10, type:'F'},
    \ #{header:  'wgt', len:10, type:'F'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

function s:Card5(args)
  let line = a:args[0]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header: 'p1', len:10, type:'F'},
    \ #{header: 'p2', len:10, type:'F'},
    \ #{header: 'p3', len:10, type:'F'},
    \ #{header: 'p4', len:10, type:'F'},
    \ #{header: 'p5', len:10, type:'F'},
    \ #{header: 'p6', len:10, type:'F'},
    \ #{header: 'p7', len:10, type:'F'},
    \ #{header: 'p8', len:10, type:'F'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

"-------------------------------------EOF---------------------------------------
