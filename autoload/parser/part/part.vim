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

"-------------------------------------------------------------------------------
"    CLASS
"-------------------------------------------------------------------------------

function! parser#part#part#Part() dict

  "-----------------------------------------------------------------------------
  " Class:
  "   Represent *PART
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
  let s:cards += [function('s:Card1')]
  let s:cards += [function('s:Card2')]
  " list of options in keyword
  let options = self.name[1:]
              \ ->substitute('\cATTACHMENT_NODES','ATTACHMENTNODES','')
              \ ->split('_')[1:]
  for opt in options
    if opt =~? 'INERTIA'
      let s:cards += [function('s:Card3')]
      let s:cards += [function('s:Card4')]
      let s:cards += [function('s:Card5')]
    elseif opt =~? 'REPOSITION'
      let s:cards += [function('s:Card7')]
    elseif opt =~? 'CONTACT'
      let s:cards += [function('s:Card8')]
    elseif opt =~? 'PRINT'
      let s:cards += [function('s:Card9')]
    elseif opt =~? 'ATTACHMENTNODES'
      let s:cards += [function('s:Card10')]
    endif
  endfor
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
  let s:lines += [a:line] 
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

function s:Card1(args)
  let pos = a:args[0]
  let line = a:args[1]
  let lnum = a:args[2]
  let s:inst.title = line->trim()
  let s:inst.lnum = lnum
  let s:lines += [line] 
  let s:layout += [[
    \ #{header:'heading', len:80, type:'C'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

function s:Card2(args)
  let pos = a:args[0]
  let line = a:args[1]
  let s:inst.id = line[:9]->str2nr()
  let s:lines += [line] 
  let s:layout += [[
    \ #{header:   'pid', len:10, type:'I'},
    \ #{header: 'secid', len:10, type:'I'},
    \ #{header:   'mid', len:10, type:'I'},
    \ #{header: 'eosid', len:10, type:'I'},
    \ #{header:  'hgid', len:10, type:'I'},
    \ #{header:  'grav', len:10, type:'I'},
    \ #{header:'adpopt', len:10, type:'I'},
    \ #{header:  'tmid', len:10, type:'I'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

function s:Card3(args)
  let pos = a:args[0]
  let line = a:args[1]
  let ircs = line[40:49]->str2nr()
  if ircs == 1
    call insert(s:cards, function('s:Card6'), pos+3)
  endif
  let s:lines += [line] 
  let s:layout += [[
    \ #{header:    'xc', len:10, type:'F'},
    \ #{header:    'yc', len:10, type:'F'},
    \ #{header:    'zc', len:10, type:'F'},
    \ #{header:    'tm', len:10, type:'F'},
    \ #{header:  'ircs', len:10, type:'I'},
    \ #{header:'nodeid', len:10, type:'I'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

function s:Card4(args)
  let pos = a:args[0]
  let line = a:args[1]
  let s:lines += [line] 
  let s:layout += [[
    \ #{header: 'ixx', len:10, type:'F'},
    \ #{header: 'ixy', len:10, type:'F'},
    \ #{header: 'ixz', len:10, type:'F'},
    \ #{header: 'iyy', len:10, type:'F'},
    \ #{header: 'iyz', len:10, type:'F'},
    \ #{header: 'izz', len:10, type:'F'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

function s:Card5(args)
  let pos = a:args[0]
  let line = a:args[1]
  let s:lines += [line] 
  let s:layout += [[
   \ #{header: 'vtx', len:10, type:'F'},
   \ #{header: 'vty', len:10, type:'F'},
   \ #{header: 'vtz', len:10, type:'F'},
   \ #{header: 'vrx', len:10, type:'F'},
   \ #{header: 'vry', len:10, type:'F'},
   \ #{header: 'vrz', len:10, type:'F'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

function s:Card6(args)
  let pos = a:args[0]
  let line = a:args[1]
  let s:lines += [line] 
  let s:layout += [[
    \ #{header:   'xl', len:10, type:'F'},
    \ #{header:   'yl', len:10, type:'F'},
    \ #{header:   'zl', len:10, type:'F'},
    \ #{header: 'xlip', len:10, type:'F'},
    \ #{header: 'ylip', len:10, type:'F'},
    \ #{header: 'zlip', len:10, type:'F'},
    \ #{header:  'cid', len:10, type:'I'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

function s:Card7(args)
  let pos = a:args[0]
  let line = a:args[1]
  let s:lines += [line] 
  let s:layout += [[
    \ #{header:  'cmsn', len:10, type:'I'},
    \ #{header:  'mdep', len:10, type:'I'},
    \ #{header:'movopt', len:10, type:'I'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

function s:Card8(args)
  let pos = a:args[0]
  let line = a:args[1]
  let s:lines += [line] 
  let s:layout += [[
    \ #{header:      'fs', len:10, type:'F'},
    \ #{header:      'fd', len:10, type:'F'},
    \ #{header:      'dc', len:10, type:'F'},
    \ #{header:      'vc', len:10, type:'F'},
    \ #{header:    'optt', len:10, type:'F'},
    \ #{header:     'sft', len:10, type:'F'},
    \ #{header:     'ssf', len:10, type:'F'},
    \ #{header: 'cparam8', len:10, type:'F'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

function s:Card9(args)
  let pos = a:args[0]
  let line = a:args[1]
  let s:lines += [line] 
  let s:layout += [[
    \ #{header: 'prbf', len:10, type:'I'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

function s:Card10(args)
  let pos = a:args[0]
  let line = a:args[1]
  let s:lines += [line] 
  let s:layout += [[
    \ #{header: 'ansid', len:10, type:'I'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

"-------------------------------------EOF---------------------------------------
