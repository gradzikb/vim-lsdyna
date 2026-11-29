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

function! parser#section#shell#Section() dict

  "-----------------------------------------------------------------------------
  " Class:
  "   Represent *SECTION_SHELL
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
  let s:cards += [function('s:Card2')]
  if self.name =~? '_EFG'
    let s:cards += [function('s:Card4Efg')]
  elseif self.name =~? '_THERMAL'
    let s:cards += [function('s:Card4Thermal')]
  elseif self.name =~? '_XFEM'
    let s:cards += [function('s:Card4Xfem')]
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
    \ #{header:    'shrf', len:10, type:'F'},
    \ #{header:     'nip', len:10, type:'I'},
    \ #{header:   'propt', len:10, type:'F'},
    \ #{header: 'qr/irid', len:10, type:'F'},
    \ #{header:   'icomp', len:10, type:'I'},
    \ #{header:   'setyp', len:10, type:'I'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]

  " optional angle cards
  let layout = s:LAYOUT[-1]->copy()->map({_,i->i.len})
  let col = line->s:Split(layout)
  let icomp = col[6]->str2nr()
  let nip = col[3]->str2nr()
  let nip = nip==0 ? 2 : nip
  if icomp == 1
    for i in range(ceil(nip/8.0)->float2nr())
      call insert(s:cards, function('s:Card3'), dlnum+2)
    endfor 
  endif

  let s:inst.id = col[0]->str2nr()
  let s:inst.title = s:local->has_key('title') ? s:local.title : ''
  let s:inst.lnum = lnum
endfunction

function s:Card2(args)
  let line = a:args[0]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header:     't1', len:10, type:'F'},
    \ #{header:     't2', len:10, type:'F'},
    \ #{header:     't3', len:10, type:'F'},
    \ #{header:     't4', len:10, type:'F'},
    \ #{header:   'nloc', len:10, type:'F'},
    \ #{header:  'marea', len:10, type:'F'},
    \ #{header:   'idof', len:10, type:'F'},
    \ #{header: 'edgset', len:10, type:'I'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

function s:Card3(args)
  let line = a:args[0]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header: 'b1', len:10, type:'F'},
    \ #{header: 'b2', len:10, type:'F'},
    \ #{header: 'b3', len:10, type:'F'},
    \ #{header: 'b4', len:10, type:'F'},
    \ #{header: 'b5', len:10, type:'F'},
    \ #{header: 'b6', len:10, type:'F'},
    \ #{header: 'b7', len:10, type:'F'},
    \ #{header: 'b8', len:10, type:'F'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

function s:Card4Efg(args)
  let line = a:args[0]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header:      'dx', len:10, type:'F'},
    \ #{header:      'dy', len:10, type:'F'},
    \ #{header: 'ispline', len:10, type:'I'},
    \ #{header:   'idila', len:10, type:'I'},
    \ #{header:    'iebt', len:10, type:'I'},
    \ #{header:    'idim', len:10, type:'I'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

function s:Card4Thermal(args)
  let line = a:args[0]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header: 'ithelfm', len:10, type:'I'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

function s:Card4Xfem(args)
  let line = a:args[0]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header:   'cmid', len:10, type:'I'},
    \ #{header: 'baselm', len:10, type:'I'},
    \ #{header: 'domint', len:10, type:'I'},
    \ #{header: 'failcr', len:10, type:'I'},
    \ #{header: 'propcr', len:10, type:'I'},
    \ #{header: 'lprint', len:10, type:'I'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

"-------------------------------------EOF---------------------------------------
