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

function! parser#define#coordinate#Define() dict

  "-----------------------------------------------------------------------------
  " Class:
  "   Represent *DEFINE_COORDINATE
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
  if self.name =~? '_TITLE'
    let s:cards += [function('s:CardTitle')]
  endif
  if self.name =~? '_NODES'
    let s:cards += [function('s:Card1nodes')]
  elseif self.name =~? '_SYSTEM'
    let s:cards += [function('s:Card1system')]
    let s:cards += [function('s:Card2system')]
    if self.name =~? '_IGES'
      let s:cards += [function('s:Card3system')]
    endif
  elseif self.name =~? '_VECTOR'
    let s:cards += [function('s:Card1vector')]
  endif
  let inst_cards = s:cards->copy() 

  "-----------------------------------------------------------------------------
  " main loop over datalines
  let insts = [] " list to collect keyword instances
  let s:inst = self->copy()
  let dlnr = 0 " dataline number
  for i in range(1, self.lines->len()-1)

    let s:lines += [self.lines[i]]

    let args = [dlnr, self.lines[i], self.FIRST+i]

    if self.lines[i][0] == '$'
      call s:CardComment(args)
    else
      call call(s:cards->get(dlnr, function('s:CardUnknown')), [args])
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
        let s:cards = inst_cards->copy()
      else
        " next dataline
        let dlnr += 1
      endif
    endif
  
  endfor

  "-----------------------------------------------------------------------------
  let self.layout = s:LAYOUT
 
  return insts

endfunction

"-------------------------------------------------------------------------------
"    Card functions
"-------------------------------------------------------------------------------

function s:CardComment(args)
  let pos  = a:args[0]
  let line = a:args[1]
  let lnum = a:args[2]

  let s:layout += [[
    \ #{header:'comment', len:80, type:'C'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

function s:CardUnknown(args)
  let pos  = a:args[0]
  let line = a:args[1]
  let lnum = a:args[2]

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

function s:CardTitle(args)
  let pos  = a:args[0]
  let line = a:args[1]
  let lnum = a:args[2]

  let s:layout += [[
    \ #{header: 'title', len:80, type:'C'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]

  let s:local.title = line->trim()
endfunction

function s:Card1nodes(args)
  let pos  = a:args[0]
  let line = a:args[1]
  let lnum = a:args[2]

  let s:layout += [[
    \ #{header: 'cid', len:10, type:'I'},
    \ #{header:  'n1', len:10, type:'I'},
    \ #{header:  'n2', len:10, type:'I'},
    \ #{header:  'n3', len:10, type:'I'},
    \ #{header:'flag', len:10, type:'I'},
    \ #{header: 'dir', len:10, type:'C'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]

  let layout = s:LAYOUT[-1]->copy()->map({_,i->i.len})
  let col = line->s:Split(layout)
  let s:inst.id = col[0]->str2nr()
  let s:inst.title = get(s:local, 'title', '')->trim()
  let s:inst.lnum = lnum
endfunction

function s:Card1system(args)
  let pos  = a:args[0]
  let line = a:args[1]
  let lnum = a:args[2]

  let s:layout += [[
    \ #{header: 'cid', len:10, type:'I'},
    \ #{header:  'x0', len:10, type:'F'},
    \ #{header:  'y0', len:10, type:'F'},
    \ #{header:  'z0', len:10, type:'F'},
    \ #{header:  'xl', len:10, type:'F'},
    \ #{header:  'yl', len:10, type:'F'},
    \ #{header:  'zl', len:10, type:'F'},
    \ #{header:'cidl', len:10, type:'I'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]

  let layout = s:LAYOUT[-1]->copy()->map({_,i->i.len})
  let col = line->s:Split(layout)
  let s:inst.id = col[0]->str2nr()
  let s:inst.title = get(s:local, 'title', '')->trim()
  let s:inst.lnum = lnum
endfunction

function s:Card2system(args)
  let pos  = a:args[0]
  let line = a:args[1]
  let lnum = a:args[2]

  let s:layout += [[
    \ #{header:  'xp', len:10, type:'F'},
    \ #{header:  'yp', len:10, type:'F'},
    \ #{header:  'zp', len:10, type:'F'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

function s:Card3system(args)
  let pos  = a:args[0]
  let line = a:args[1]
  let lnum = a:args[2]

  let s:layout += [[
    \ #{header: 'filename', len:80, type:'C'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

function s:Card1vector(args)
  let pos  = a:args[0]
  let line = a:args[1]
  let lnum = a:args[2]

  let s:layout += [[
    \ #{header: 'cid', len:10, type:'I'},
    \ #{header:  'xx', len:10, type:'F'},
    \ #{header:  'yx', len:10, type:'F'},
    \ #{header:  'zx', len:10, type:'F'},
    \ #{header:  'xv', len:10, type:'F'},
    \ #{header:  'yv', len:10, type:'F'},
    \ #{header:  'zv', len:10, type:'F'},
    \ #{header: 'nid', len:10, type:'I'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]

  let layout = s:LAYOUT[-1]->copy()->map({_,i->i.len})
  let col = line->s:Split(layout)
  let s:inst.id = col[0]->str2nr()
  let s:inst.title = get(s:local, 'title', '')->trim()
  let s:inst.lnum = lnum
endfunction

"-------------------------------------EOF---------------------------------------
