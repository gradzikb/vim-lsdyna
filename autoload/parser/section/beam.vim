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

function! parser#section#beam#Section() dict

  "-----------------------------------------------------------------------------
  " Class:
  "   Represent *SECTION_BEAM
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
  let s:cards += [function('s:Card1')]
  if self.name =~? 'TITLE'
    call insert(s:cards, function('s:CardTitle'), 0)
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
  let lnum = a:args[1]
  let s:local.title = line->trim()
  let s:lines += [line] 
  let s:layout += [[
    \ #{header:'title', len:80, type:'C'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

function s:Card1(args)
  let line  = a:args[0]
  let lnum  = a:args[1]
  let dlnum = a:args[2]

  let s:elform = line[10:19]->str2nr()
  let s:elform = s:elform==0 ? 1 : s:elform
  if s:elform==1 || s:elform==11
    call insert(s:cards, function('s:Card2a'), dlnum+1)
  elseif s:elform==2 || s:elform==3 || s:elform==12 || s:elform==13
    call insert(s:cards, function('s:Card2b'), dlnum+1)
  elseif s:elform==4 || s:elform==5
    call insert(s:cards, function('s:Card2c'), dlnum+1)
  elseif s:elform==6
    call insert(s:cards, function('s:Card2d'), dlnum+1)
  elseif s:elform==7 || s:elform==8
    call insert(s:cards, function('s:Card2e'), dlnum+1)
  elseif s:elform==9
    call insert(s:cards, function('s:Card2f'), dlnum+1)
  elseif s:elform==14
    call insert(s:cards, function('s:Card2g'), dlnum+1)
  endif

  let s:lines += [line] 
  let s:layout += [[
    \ #{header:   'secid', len:10, type:'I'},
    \ #{header:  'elform', len:10, type:'I'},
    \ #{header:    'shrf', len:10, type:'F'},
    \ #{header:     'nip', len:10, type:'F'},
    \ #{header:   'propt', len:10, type:'F'},
    \ #{header: 'qr/irid', len:10, type:'F'},
    \ #{header:   'icomp', len:10, type:'I'},
    \ #{header:   'setyp', len:10, type:'I'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]

  let layout = s:LAYOUT[-1]->copy()->map({_,i->i.len})
  let col = line->s:Split(layout)
  let s:inst.id = col[0]->str2nr()
  let s:inst.title = s:local->has_key('title') ? s:local.title : ''
  let s:inst.lnum = lnum

endfunction

function s:Card2a(args)
  let line = a:args[0]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header:   'ts1', len:10, type:'F'},
    \ #{header:   'ts2', len:10, type:'F'},
    \ #{header:   'tt1', len:10, type:'F'},
    \ #{header:   'tt2', len:10, type:'F'},
    \ #{header: 'nsloc', len:10, type:'F'},
    \ #{header: 'ntloc', len:10, type:'F'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

function s:Card2b(args)
  let line  = a:args[0]
  "let lnum  = a:args[1]
  let dlnum = a:args[2]

  let s:lines += [line] 
  if line[:9] =~? 'SECTION'
    let s:layout += [[
      \ #{header: 'stype', len:10, type:'C'},
      \ #{header:    'd1', len:10, type:'F'},
      \ #{header:    'd2', len:10, type:'F'},
      \ #{header:    'd3', len:10, type:'F'},
      \ #{header:    'd4', len:10, type:'F'},
      \ #{header:    'd5', len:10, type:'F'},
      \ #{header:    'd6', len:10, type:'F'},
      \ ]]
  else
    if s:elform == 2 
      let s:layout += [[
        \ #{header:   'a', len:10, type:'F'},
        \ #{header: 'iss', len:10, type:'F'},
        \ #{header: 'itt', len:10, type:'F'},
        \ #{header:   'j', len:10, type:'F'},
        \ #{header:  'sa', len:10, type:'F'},
        \ #{header: 'ist', len:10, type:'F'},
        \ ]]
    elseif s:elform == 3 
      let s:layout += [[
        \ #{header:      'a', len:10, type:'F'},
        \ #{header:  'rampt', len:10, type:'F'},
        \ #{header: 'stress', len:10, type:'F'},
        \ ]]
    elseif s:elform == 12 
      let s:layout += [[
        \ #{header:   'a', len:10, type:'F'},
        \ #{header: 'iss', len:10, type:'F'},
        \ #{header: 'itt', len:10, type:'F'},
        \ #{header:   'j', len:10, type:'F'},
        \ #{header:  'sa', len:10, type:'F'},
        \ #{header: 'ist', len:10, type:'F'},
        \ ]]
        call insert(s:cards, function('s:Card3'), dlnum+1)
    elseif s:elform == 13 
      let s:layout += [[
        \ #{header:   'a', len:10, type:'F'},
        \ #{header: 'iss', len:10, type:'F'},
        \ #{header: 'itt', len:10, type:'F'},
        \ #{header:   'j', len:10, type:'F'},
        \ #{header:  'sa', len:10, type:'F'},
        \ #{header: 'ist', len:10, type:'F'},
        \ ]]
    endif
  endif
  let s:LAYOUT += [s:layout[-1]]
endfunction

function s:Card2c(args)
  let line  = a:args[0]
  "let lnum  = a:args[1]
  "let dlnum = a:args[2]

  let line = a:args[1]
  let s:lines += [line] 
  let s:layout += [[
    \ #{header: 'ts1', len:10, type:'F'},
    \ #{header: 'ts2', len:10, type:'F'},
    \ #{header: 'tt1', len:10, type:'F'},
    \ #{header: 'tt2', len:10, type:'F'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

function s:Card2d(args)
  let line  = a:args[0]
  "let lnum  = a:args[1]
  "let dlnum = a:args[2]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header:    'vol', len:10, type:'F'},
    \ #{header:   'iner', len:10, type:'F'},
    \ #{header:    'cid', len:10, type:'F'},
    \ #{header:     'ca', len:10, type:'F'},
    \ #{header: 'offset', len:10, type:'F'},
    \ #{header:  'rrcon', len:10, type:'F'},
    \ #{header:  'srcon', len:10, type:'F'},
    \ #{header:  'trcon', len:10, type:'F'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

function s:Card2e(args)
  let line  = a:args[0]
  "let lnum  = a:args[1]
  "let dlnum = a:args[2]

  let line = a:args[1]
  let s:lines += [line] 
  let s:layout += [[
   \ #{header: 'ts1', len:10, type:'F'},
   \ #{header: 'ts2', len:10, type:'F'},
   \ #{header: 'tt1', len:10, type:'F'},
   \ #{header: 'tt2', len:10, type:'F'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

function s:Card2f(args)
  let line  = a:args[0]
  "let lnum  = a:args[1]
  "let dlnum = a:args[2]

  let line = a:args[1]
  let s:lines += [line] 
  let s:layout += [[
    \ #{header:   'ts1', len:10, type:'F'},
    \ #{header:   'ts2', len:10, type:'F'},
    \ #{header:   'tt1', len:10, type:'F'},
    \ #{header:   'tt2', len:10, type:'F'},
    \ #{header: 'print', len:10, type:'F'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

function s:Card2g(args)
  let line  = a:args[0]
  "let lnum  = a:args[1]
  "let dlnum = a:args[2]

  let line = a:args[1]
  let s:lines += [line] 
  let s:layout += [[
    \ #{header:    'pr', len:10, type:'F'},
    \ #{header: 'iovpr', len:10, type:'F'},
    \ #{header:'iprstr', len:10, type:'F'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

function s:Card3(args)
  let line  = a:args[0]
  "let lnum  = a:args[1]
  "let dlnum = a:args[2]

  let line = a:args[1]
  let s:lines += [line] 
  let s:layout += [[
    \ #{header:  'ys', len:10, type:'F'},
    \ #{header:  'zs', len:10, type:'F'},
    \ #{header: 'iyr', len:10, type:'F'},
    \ #{header: 'izr', len:10, type:'F'},
    \ #{header: 'irr', len:10, type:'F'},
    \ #{header:  'iw', len:10, type:'F'},
    \ #{header: 'iwr', len:10, type:'F'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

"-------------------------------------EOF---------------------------------------
