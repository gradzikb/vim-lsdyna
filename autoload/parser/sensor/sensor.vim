"-------------------------------------BOF---------------------------------------
"
" Vim filetype plugin file
"
" Language:     VIM Script
" Filetype:     LS-Dyna FE solver input file
" Maintainer:   Bartosz Gradzik <bartosz.gradzik@hotmail.com>
" Last Change:  08.08.2022
"
"-------------------------------------------------------------------------------

let s:Split = function('lsdyna_common#Split')

"-------------------------------------------------------------------------------
"    CLASS
"-------------------------------------------------------------------------------

function! parser#sensor#sensor#Sensor() dict

  "-----------------------------------------------------------------------------
  " Class:
  "   Represent *SENSOR_XXX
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
  " cards
  let s:cards = []
  if self.name =~? '_CONTROL'
    let s:cards += [function('s:Card1_Control')]
    let s:cards += [function('s:Card2_Control')]
  elseif self.name =~? '_CPM_AIRBAG'
    if self.name =~? '_ID' || self.name =~? '_TITLE'
      let s:cards += [function('s:CardId_CpmAirbag')]
    endif
    let s:cards += [function('s:Card1_CpmAirbag')]
  elseif self.name =~? '_DEFINE_CALC-MATH'
    let s:cards += [function('s:Card1_DefineCalcMath')]
  elseif self.name =~? '_DEFINE_ELEMENT'
    let s:cards += [function('s:Card1_DefineElement')]
    if self.name =~? '_SET'
      let s:cards += [function('s:Card2_DefineElement')
    endif
  elseif self.name =~? '_DEFINE_FORCE'
    let s:cards += [function('s:Card1_DefineForce')]
  elseif self.name =~? '_DEFINE_FUNCTION'
    let s:cards += [function('s:Card1_DefineFunction')]
  elseif self.name =~? '_DEFINE_MISC'
    let s:cards += [function('s:Card1_DefineMisc')]
  elseif self.name =~? '_DEFINE_NODE'
    let s:cards += [function('s:Card1_DefineNode')]
  elseif self.name =~? '_SWITCH_CALC-LOGIC'
    let s:cards += [function('s:Card1_SwitchCalcLogic')]
  elseif self.name =~? '_SWITCH'
    let s:cards += [function('s:Card1_Switch')]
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
      call call(s:cards->get(dlnr, function('s:CardUnknown')), [[self.lines[i], self.FIRST+i, dlnr]])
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

function s:CardUnknown(args)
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

"-------------------------------------------------------------------------------
"    *SENSOR_CONTROL
"-------------------------------------------------------------------------------

function s:Card1_Control(args)
  let line  = a:args[0]
  let lnum  = a:args[1]
  let dlnum = a:args[2]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header: 'cntlid', len:10, type:'I'},
    \ #{header:   'type', len:10, type:'C'},
    \ #{header: 'typeid', len:10, type:'I'},
    \ #{header:'timeoff', len:10, type:'I'},
    \ #{header:   'nrep', len:10, type:'I'},
    \ #{header:  'estyp', len:10, type:'C'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]

  let layout = s:LAYOUT[-1]->copy()->map({_,i->i.len})
  let col = line->s:Split(layout)
  let s:inst.id = col[0]->str2nr()
  let s:inst.title = col[1]->trim()
  let s:inst.lnum = lnum
endfunction

function s:Card2_Control(args)
  let line  = a:args[0]
  let lnum  = a:args[1]
  let dlnum = a:args[2]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header: 'initstt', len:10, type:'C'},
    \ #{header:   'swit1', len:10, type:'I'},
    \ #{header:   'swit2', len:10, type:'I'},
    \ #{header:   'swit3', len:10, type:'I'},
    \ #{header:   'swit4', len:10, type:'I'},
    \ #{header:   'swit5', len:10, type:'I'},
    \ #{header:   'swit6', len:10, type:'I'},
    \ #{header:   'swit7', len:10, type:'I'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

"-------------------------------------------------------------------------------
"    *SENSOR_CPM_AIRBAG
"-------------------------------------------------------------------------------

function s:CardId_CpmAirbag(args)
  let line  = a:args[0]
  let lnum  = a:args[1]
  let dlnum = a:args[2]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header:      'id', len:10, type:'I'},
    \ #{header: 'heading', len:70, type:'C'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]

  let layout = s:LAYOUT[-1]->copy()->map({_,i->i.len})
  let col = line->s:Split(layout)
  let s:local.id = col[0]
  let s:local.title = col[1]
endfunction

function s:Card1_CpmAirbag(args)
  let line  = a:args[0]
  let lnum  = a:args[1]
  let dlnum = a:args[2]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header:  'cpmid', len:10, type:'I'},
    \ #{header: 'switid', len:10, type:'I'},
    \ #{header: 'tbirth', len:10, type:'F'},
    \ #{header: 'tdeath', len:10, type:'F'},
    \ #{header:    'tdr', len:10, type:'F'},
    \ #{header:  'defps', len:10, type:'I'},
    \ #{header:  'rbpid', len:10, type:'I'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]

  let layout = s:LAYOUT[-1]->copy()->map({_,i->i.len})
  let col = line->s:Split(layout)
  let s:inst.id = get(s:local, 'id', col[0])->str2nr()
  let s:inst.title = get(s:local, 'title', '')->trim()
  let s:inst.lnum = lnum
endfunction

"-------------------------------------------------------------------------------
"    *SENSOR_DEFINE_CALC_MATH
"-------------------------------------------------------------------------------

function s:Card1_DefineCalcMath(args)
  let line  = a:args[0]
  let lnum  = a:args[1]
  let dlnum = a:args[2]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header: 'sensid', len:10, type:'I'},
    \ #{header:   'calc', len:10, type:'C'},
    \ #{header:  'sens1', len:10, type:'I'},
    \ #{header:  'sens2', len:10, type:'I'},
    \ #{header:  'sens3', len:10, type:'I'},
    \ #{header:  'sens4', len:10, type:'I'},
    \ #{header:  'sens5', len:10, type:'I'},
    \ #{header:  'sens6', len:10, type:'I'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]

  let layout = s:LAYOUT[-1]->copy()->map({_,i->i.len})
  let col = line->s:Split(layout)
  let s:inst.id = col[0]->str2nr()
  let s:inst.title = col[1]->trim()
  let s:inst.lnum = lnum
endfunction

"-------------------------------------------------------------------------------
"    *SENSOR_DEFINE_ELEMENT
"-------------------------------------------------------------------------------

function s:Card1_DefineElement(args)
  let line  = a:args[0]
  let lnum  = a:args[1]
  let dlnum = a:args[2]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header: 'sensid', len:10, type:'I'},
    \ #{header:  'etype', len:10, type:'C'},
    \ #{header: 'elemid', len:10, type:'I'},
    \ #{header:   'comp', len:10, type:'C'},
    \ #{header:  'ctype', len:10, type:'C'},
    \ #{header:  'layer', len:10, type:'C'},
    \ #{header:     'sf', len:10, type:'F'},
    \ #{header:    'pwr', len:10, type:'F'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]

  let layout = s:LAYOUT[-1]->copy()->map({_,i->i.len})
  let col = line->s:Split(layout)
  let s:inst.id = col[0]->str2nr()
  let s:inst.title = col[1]->trim()..' '..col[3]->trim()..' '..col[4]->trim()
  let s:inst.lnum = lnum
endfunction

function s:Card2_DefineElement(args)
  let line  = a:args[0]
  let lnum  = a:args[1]
  let dlnum = a:args[2]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header: 'setopt', len:10, type:'C'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]
endfunction

"-------------------------------------------------------------------------------
"    *SENSOR_DEFINE_FORCE
"-------------------------------------------------------------------------------

function s:Card1_DefineForce(args)
  let line  = a:args[0]
  let lnum  = a:args[1]
  let dlnum = a:args[2]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header: 'sensid', len:10, type:'I'},
    \ #{header:  'ftype', len:10, type:'C'},
    \ #{header: 'typeid', len:10, type:'I'},
    \ #{header:    'vid', len:10, type:'C'},
    \ #{header:    'crd', len:10, type:'I'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]

  let layout = s:LAYOUT[-1]->copy()->map({_,i->i.len})
  let col = line->s:Split(layout)
  let s:inst.id = col[0]->str2nr()
  let s:inst.title = col[1]->trim()..' '..col[3]->trim()
  let s:inst.lnum = lnum
endfunction

"-------------------------------------------------------------------------------
"    *SENSOR_DEFINE_FUNCTION
"-------------------------------------------------------------------------------

function s:Card1_DefineFunction(args)
  let line  = a:args[0]
  let lnum  = a:args[1]
  let dlnum = a:args[2]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header: 'sensid', len:10, type:'I'},
    \ #{header:   'func', len:10, type:'I'},
    \ #{header:  'sens1', len:10, type:'I'},
    \ #{header:  'sens2', len:10, type:'I'},
    \ #{header:  'sens3', len:10, type:'I'},
    \ #{header:  'sens4', len:10, type:'I'},
    \ #{header:  'sens5', len:10, type:'I'},
    \ #{header:  'sens6', len:10, type:'I'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]

  let layout = s:LAYOUT[-1]->copy()->map({_,i->i.len})
  let col = line->s:Split(layout)
  let s:inst.id = col[0]->str2nr()
  let s:inst.title = ''
  let s:inst.lnum = lnum

  let sens1 = col[2]->str2nr()
  if sens1 < -5
    for i in range(ceil((abs(sens1)-5)/8.0)->float2nr())
      let s:cards += [function('s:Card2_DefineFunction')]
    endfor
  endif

endfunction

function s:Card2_DefineFunction(args)
  let line  = a:args[0]
  let lnum  = a:args[1]
  let dlnum = a:args[2]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header:  'sens7', len:10, type:'I'},
    \ #{header:  'sens8', len:10, type:'I'},
    \ #{header:  'sens9', len:10, type:'I'},
    \ #{header: 'sens10', len:10, type:'I'},
    \ #{header: 'sens11', len:10, type:'I'},
    \ #{header: 'sens12', len:10, type:'I'},
    \ #{header: 'sens13', len:10, type:'I'},
    \ #{header: 'sens14', len:10, type:'I'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]

endfunction

"-------------------------------------------------------------------------------
"    *SENSOR_DEFINE_MISC
"-------------------------------------------------------------------------------

function s:Card1_DefineMisc(args)
  let line  = a:args[0]
  let lnum  = a:args[1]
  let dlnum = a:args[2]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header: 'sensid', len:10, type:'I'},
    \ #{header:  'mtype', len:10, type:'I'},
    \ #{header:     'i0', len:10, type:'C'},
    \ #{header:     'i1', len:10, type:'C'},
    \ #{header:     'i2', len:10, type:'C'},
    \ #{header:     'i3', len:10, type:'C'},
    \ #{header:     'i4', len:10, type:'C'},
    \ #{header:     'i5', len:10, type:'C'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]

  let layout = s:LAYOUT[-1]->copy()->map({_,i->i.len})
  let col = line->s:Split(layout)
  let s:inst.id = col[0]->str2nr()
  let s:inst.title = col[1]->trim()
  let s:inst.lnum = lnum

endfunction

"-------------------------------------------------------------------------------
"    *SENSOR_DEFINE_NODE
"-------------------------------------------------------------------------------

function s:Card1_DefineNode(args)
  let line  = a:args[0]
  let lnum  = a:args[1]
  let dlnum = a:args[2]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header: 'sensid', len:10, type:'I'},
    \ #{header:  'node1', len:10, type:'I'},
    \ #{header:  'node2', len:10, type:'I'},
    \ #{header:    'vid', len:10, type:'I'},
    \ #{header:  'empty', len:10, type:'C'},
    \ #{header:  'ctype', len:10, type:'C'},
    \ #{header: 'setopt', len:10, type:'C'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]

  let layout = s:LAYOUT[-1]->copy()->map({_,i->i.len})
  let col = line->s:Split(layout)
  let s:inst.id = col[0]->str2nr()
  let s:inst.title = col[5]->trim()
  let s:inst.lnum = lnum

endfunction

"-------------------------------------------------------------------------------
"    *SENSOR_SWITCH
"-------------------------------------------------------------------------------

function s:Card1_Switch(args)
  let line  = a:args[0]
  let lnum  = a:args[1]
  let dlnum = a:args[2]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header: 'switid', len:10, type:'I'},
    \ #{header:  'empty', len:10, type:'C'},
    \ #{header: 'sensid', len:10, type:'I'},
    \ #{header:  'logic', len:10, type:'C'},
    \ #{header:  'value', len:10, type:'F'},
    \ #{header:'filtrid', len:10, type:'I'},
    \ #{header: 'timwin', len:10, type:'F'},
    \ #{header: 'tdelay', len:10, type:'F'},
    \ ]]
  let s:LAYOUT += [s:layout[-1]]

  let layout = s:LAYOUT[-1]->copy()->map({_,i->i.len})
  let col = line->s:Split(layout)
  let s:inst.id = col[0]->str2nr()
  let s:inst.title = col[3]->trim()
  let s:inst.lnum = lnum

endfunction

"-------------------------------------------------------------------------------
"    *SENSOR_SWITCH_CALC-LOGIC
"-------------------------------------------------------------------------------

function s:Card1_SwitchCalcLogic(args)
  let line  = a:args[0]
  let lnum  = a:args[1]
  let dlnum = a:args[2]

  if line =~? '^\s*+'

    let s:lines += [line] 
    let s:layout += [[
      \ #{header:      '+', len:10, type:'C'},
      \ #{header:  'swit8', len:10, type:'I'},
      \ #{header:  'swit9', len:10, type:'I'},
      \ #{header: 'swit10', len:10, type:'I'},
      \ #{header: 'swit11', len:10, type:'I'},
      \ #{header: 'swit12', len:10, type:'I'},
      \ #{header: 'swit13', len:10, type:'I'},
      \ #{header: 'swit14', len:10, type:'I'},
      \ ]]
    let s:LAYOUT += [s:layout[-1]]

  else

    let s:lines += [line] 
    let s:layout += [[
      \ #{header: 'switid', len:10, type:'I'},
      \ #{header:  'swit1', len:10, type:'I'},
      \ #{header:  'swit2', len:10, type:'I'},
      \ #{header:  'swit3', len:10, type:'I'},
      \ #{header:  'swit4', len:10, type:'I'},
      \ #{header:  'swit5', len:10, type:'I'},
      \ #{header:  'swit6', len:10, type:'I'},
      \ #{header:  'swit7', len:10, type:'I'},
      \ ]]
    let s:LAYOUT += [s:layout[-1]]

    let layout = s:LAYOUT[-1]->copy()->map({_,i->i.len})
    let col = line->s:Split(layout)
    let s:inst.id = col[0]->str2nr()
    let s:inst.title = ''
    let s:inst.lnum = lnum

  endif

endfunction
"-------------------------------------EOF---------------------------------------
