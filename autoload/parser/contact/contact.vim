"-------------------------------------BOF---------------------------------------
"
" Vim filetype plugin file
"
" Language:     VIM Script
" Filetype:     LS-Dyna FE solver input file
" Maintainer:   Bartosz Gradzik <bartosz.gradzik@hotmail.com>
" Last Change:  04.08.2022
"-------------------------------------------------------------------------------

let s:Split = function('lsdyna_common#Split')

"-------------------------------------------------------------------------------
"    CLASS
"-------------------------------------------------------------------------------

function! parser#contact#contact#Contact() dict

  "-----------------------------------------------------------------------------
  " Class:
  "   Represent *CONTACT_ keyword object.
  "-----------------------------------------------------------------------------

  " members and methods starting with '_' will not be inherit
  call filter(self, 'v:key[0] != "_"')

  " local variables
  let datalines  = self.Datalines()

  " child class memebrs
  let self.Layout = function('s:Layout')
  let self.id    = self.name =~? '_ID\|_TITLE' ? str2nr(datalines[1][:9]) : 0
  let self.title = self.name =~? '_ID\|_TITLE' ? trim(datalines[1][10:])  : ''

  return [self]

endfunction

"-------------------------------------------------------------------------------
"    METHODS
"-------------------------------------------------------------------------------

function! s:Layout(...) dict

  let s:lines = []

  let s:layout = [[
    \ #{header:'kwname', len:80, type:'C'}
    \ ]]

  "-----------------------------------------------------------------------------
  " set cards list
  let s:cards = []
  if self.name =~? '_ID'
    let s:cards += [function('s:CardID')]
  endif
  if self.name =~? '_MPP'
    let s:cards += [function('s:CardMPP')]
  endif
  let s:cards += [function('s:Card1')]
  let s:cards += [function('s:Card2')]
  let s:cards += [function('s:Card3')]
  if self.name =~? 'CONTACT_AUTOMATIC_SURFACE_TO_SURFACE_TIEBREAK_USER' ||
   \ self.name =~? 'CONTACT_AUTOMATIC_ONE_WAY_SURFACE_TO_SURFACE_TIEBREAK_USER'
    let s:cards += [function('s:Card4b')]
  elseif self.name =~? 'AUTOMATIC_\w\+_TIEBREAK'
    let s:cards += [function('s:Card4a1')]
    let s:damping = self.name =~? '_DAMPING' ? v:true : v:false
    "let s:cards += [function('s:Card4a2')]
    "let s:cards += [function('s:Card4a3')]
    "let s:cards += [function('s:Card4a4')]
  elseif self.name =~? 'CONTACT_AUTOMATIC_SURFACE_TO_SURFACE_COMPOSITE' ||
       \ self.name =~? 'CONTACT_AUTOMATIC_SURFACE_TO_SURFACE_LUBRICATION'
    let s:cards += [function('s:Card4c')]
  elseif self.name =~? 'CONTACT_AUTOMATIC_SINGLE_SURFACE_TIED'
    let s:cards += [function('s:Card4d')]
  elseif self.name =~? 'CONTACT_AUTOMATIC_SURFACE_TO_SURFACE_TIED_WELD' ||
       \ self.name =~? 'CONTACT_AUTOMATIC_SURFACE_TO_SURFACE_MORTAR_TIED_WELD'
    let s:cards += [function('s:Card4e')]
  elseif self.name =~? 'CONTACT_CONSTRAINT_NODES_TO_SURFACE' ||
       \ self.name =~? 'CONTACT_CONSTRAINT_SURFACE_TO_SURFACE'
    let s:cards += [function('s:Card4f')]
  elseif self.name =~? 'CONTACT_DRAWBEAD_INITIALIZE'
    let s:cards += [function('s:Card4g1')]
    let s:cards += [function('s:Card4g2')]
  elseif self.name =~? 'CONTACT_DRAWBEAD'
    let s:cards += [function('s:Card4g1')]
  elseif self.name =~? 'CONTACT_ERODING_NODES_TO_SURFACE' ||
       \ self.name =~? 'CONTACT_ERODING_SINGLE_SURFACE' ||
       \ self.name =~? 'CONTACT_ERODING_SURFACE_TO_SURFACE'
    let s:cards += [function('s:Card4h')]
  elseif self.name =~? 'CONTACT_NODES_TO_SURFACE_INTERFERENCE' ||
       \ self.name =~? 'CONTACT_ONE_WAY_SURFACE_TO_SURFACE_INTERFERENCE' ||
       \ self.name =~? 'CONTACT_SURFACE_TO_SURFACE_INTERFERENCE'
    let s:cards += [function('s:Card4i')]
  elseif self.name =~? 'CONTACT_RIGID_NODES_TO_RIGID_BODY' ||
       \ self.name =~? 'CONTACT_RIGID_BODY_ONE_WAY_TO_RIGID_BODY' ||
       \ self.name =~? 'CONTACT_RIGID_BODY_TWO_WAY_TO_RIGID_BODY'
    let s:cards += [function('s:Card4j')]
  elseif self.name =~? 'CONTACT_TIEBREAK_NODES_TO_SURFACE' ||
       \ self.name =~? 'CONTACT_TIEBREAK_NODES_ONLY'
    let s:cards += [function('s:Card4k')]
  elseif self.name =~? 'CONTACT_TIEBREAK_SURFACE_TO_SURFACE' ||
       \ self.name =~? 'CONTACT_TIEBREAK_SURFACE_TO_SURFACE_ONLY'
    let s:cards += [function('s:Card4l')]
  elseif self.name =~? 'CONTACT_SURFACE_TO_SURFACE_CONTRACTION_JOINT'
    let s:cards += [function('s:Card4m')]
  endif
  if self.name =~? 'THERMAL'
    let s:cards += [function('s:CardThermal1')]
  endif
  if self.name =~? 'THERMAL_FRICTION'
    let s:cards += [function('s:CardThermal2')]
    "let s:cards += [function('s:CardThermal3')
  endif
  if self.name =~? '_ORTHO_FRICTION'
    let s:cards += [function('s:CardOrtho1')]
    let s:cards += [function('s:CardOrtho2')]
    let s:cards += [function('s:CardOrtho3')]
    let s:cards += [function('s:CardOrtho4')]
  endif
  let s:cards += [function('s:CardA')]
  let s:cards += [function('s:CardB')]
  let s:cards += [function('s:CardC')]
  let s:cards += [function('s:CardD')]
  let s:cards += [function('s:CardE')]
  let s:cards += [function('s:CardF')]

  "-----------------------------------------------------------------------------
  " main loop over datalines
  let dlnr = 0 " dataline number
  for i in range(1, self.lines->len()-1)
    if self.lines[i][0] == '$'
      call s:CardComment()
    else
      call call(s:cards[dlnr], [[dlnr, self.lines[i]]])
      let dlnr += 1
    endif
  endfor

  "-----------------------------------------------------------------------------
  let self.layout = s:layout
  let self.len    = 1
 
endfunction
  
"-------------------------------------------------------------------------------
"    CARDS
"-------------------------------------------------------------------------------

function s:CardComment()
  let s:layout += [[
    \ #{header:'comment', len:80, type:'C'},
    \ ]]
endfunction

function s:CardID(args)
  let pos = a:args[0]
  let line = a:args[1]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header:      'id', len:10, type:'I'},
    \ #{header: 'heading', len:70, type:'C'},
    \ ]]
endfunction

function s:CardMPP(args)
  let pos = a:args[0]
  let line = a:args[1]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header: 'ignore', len:10, type:'I'},
    \ #{header:   'bckt', len:10, type:'I'},
    \ #{header: 'lcbckt', len:10, type:'I'},
    \ #{header: 'ns2trk', len:10, type:'I'},
    \ #{header:'inititr', len:10, type:'I'},
    \ #{header: 'parmax', len:10, type:'F'},
    \ #{header:  'empty', len:10, type:'C'},
    \ #{header: 'cparm8', len:10, type:'I'},
    \ ]]
endfunction

function s:Card1(args)
  let pos = a:args[0]
  let line = a:args[1]

  let s:lines += [line] 
  " card MPP 2
  if s:Split(line,[10])[0]->trim()=='&'
    let s:layout += [[
      \ #{header:       '&', len:10, type:'C'},
      \ #{header: 'chksegs', len:10, type:'I'},
      \ #{header:   'pensf', len:10, type:'I'},
      \ #{header: 'grpable', len:10, type:'I'},
      \ ]]
      call insert(s:cards, function('s:Card1'), pos+1)
  " card 1
  else
    let s:layout += [[
      \ #{header:  'ssid', len:10, type:'I'},
      \ #{header:  'msid', len:10, type:'I'},
      \ #{header: 'sstyp', len:10, type:'I'},
      \ #{header: 'mstyp', len:10, type:'I'},
      \ #{header:'sboxid', len:10, type:'I'},
      \ #{header:'mboxid', len:10, type:'I'},
      \ #{header:   'spr', len:10, type:'I'},
      \ #{header:   'mpr', len:10, type:'I'},
      \ ]]
  endif
endfunction

function s:Card2(args)
  let pos = a:args[0]
  let line = a:args[1]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header:    'fs', len:10, type:'F'},
    \ #{header:    'fd', len:10, type:'F'},
    \ #{header:    'dc', len:10, type:'F'},
    \ #{header:    'vc', len:10, type:'F'},
    \ #{header:   'vdc', len:10, type:'F'},
    \ #{header:'penchk', len:10, type:'I'},
    \ #{header:    'bt', len:10, type:'F'},
    \ #{header:    'dt', len:10, type:'F'},
    \ ]]
endfunction

function s:Card3(args)
  let pos = a:args[0]
  let line = a:args[1]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header:  'sfs', len:10, type:'F'},
    \ #{header:  'sfm', len:10, type:'F'},
    \ #{header:  'sst', len:10, type:'F'},
    \ #{header:  'mst', len:10, type:'F'},
    \ #{header: 'sfst', len:10, type:'F'},
    \ #{header: 'sfmt', len:10, type:'F'},
    \ #{header:  'fsf', len:10, type:'F'},
    \ #{header:  'vsf', len:10, type:'F'},
    \ ]]
endfunction

function s:Card4a1(args)
  let pos = a:args[0]
  let line = a:args[1]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header: 'option', len:10, type:'I'},
    \ #{header:   'nfls', len:10, type:'F'},
    \ #{header:   'sfls', len:10, type:'F'},
    \ #{header:  'param', len:10, type:'F'},
    \ #{header: 'eraten', len:10, type:'F'},
    \ #{header: 'erates', len:10, type:'F'},
    \ #{header:  'ct2cn', len:10, type:'F'},
    \ #{header:     'cn', len:10, type:'F'},
    \ ]]
  
  let layout = s:layout[-1]->copy()->map({_,i->i.len})
  let option = line->s:Split(layout)[0]->str2nr()
  if s:damping && (option==9 || option==11)
    call insert(s:cards, function('s:Card4a2'), pos+1)
  endif
  if option==13 || option==14
    call insert(s:cards, function('s:Card4a3'), pos+1)
    call insert(s:cards, function('s:Card4a4'), pos+2)
  endif
endfunction

function s:Card4a2(args)
  let pos = a:args[0]
  let line = a:args[1]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header: 'dmp_1', len:10, type:'F'},
    \ #{header: 'dmp_2', len:10, type:'F'},
    \ #{header: 'dmp_3', len:10, type:'F'},
    \ ]]
endfunction

function s:Card4a3(args)
  let pos = a:args[0]
  let line = a:args[1]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header:   'g1c_0', len:10, type:'F'},
    \ #{header: 'g1c_inf', len:10, type:'F'},
    \ #{header: 'edot_g1', len:10, type:'F'},
    \ #{header:      't0', len:10, type:'F'},
    \ #{header:      't1', len:10, type:'F'},
    \ #{header:  'edot_t', len:10, type:'F'},
    \ #{header:     'fg1', len:10, type:'F'},
    \ #{header:   'lcg1c', len:10, type:'F'},
    \ ]]
endfunction

function s:Card4a4(args)
  let pos = a:args[0]
  let line = a:args[1]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header:   'g2c_0', len:10, type:'F'},
    \ #{header: 'g2c_inf', len:10, type:'F'},
    \ #{header: 'edot_g2', len:10, type:'F'},
    \ #{header:      's0', len:10, type:'F'},
    \ #{header:      's1', len:10, type:'F'},
    \ #{header:  'edot_s', len:10, type:'F'},
    \ #{header:     'fg2', len:10, type:'F'},
    \ #{header:   'lcg2c', len:10, type:'F'},
    \ ]]
endfunction

function s:Card4b(args)
  let pos = a:args[0]
  let line = a:args[1]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header: 'tfail', len:10, type:'F'},
    \ #{header: 'model', len:10, type:'I'},
    \ #{header: 'cidmu', len:10, type:'I'},
    \ #{header:'cideta', len:10, type:'I'},
    \ #{header:     'd', len:10, type:'F'},
    \ ]]
endfunction

function s:CardThermal1(args)
  let pos = a:args[0]
  let line = a:args[1]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header:      'k', len:10, type:'F'},
    \ #{header:   'frad', len:10, type:'F'},
    \ #{header:     'ho', len:10, type:'F'},
    \ #{header:   'lmin', len:10, type:'F'},
    \ #{header:   'lmax', len:10, type:'F'},
    \ #{header: 'ftoslv', len:10, type:'F'},
    \ #{header: 'bc_flg', len:10, type:'I'},
    \ #{header:   'algo', len:10, type:'I'},
    \ ]]
endfunction

function s:CardThermal2(args)
  let pos = a:args[0]
  let line = a:args[1]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header:  'lcfst', len:10, type:'I'},
    \ #{header:  'lcfdt', len:10, type:'I'},
    \ #{header:'formula', len:10, type:'I'},
    \ #{header:      'a', len:10, type:'I'},
    \ #{header:      'b', len:10, type:'I'},
    \ #{header:      'c', len:10, type:'I'},
    \ #{header:      'd', len:10, type:'I'},
    \ #{header:    'lch', len:10, type:'I'},
    \ ]]

  let layout = s:layout[-1]->copy()->map({_,i->i.len})
  let formula = line->s:Split(layout)[2]->str2nr()
  if formula < 0
    for i in range(ceil(abs(formula)/8.0)->float2nr())
      call insert(s:cards, function('s:CardThermal3'), pos+1)
    endfor
  endif
endfunction

function s:CardThermal3(args)
  let pos = a:args[0]
  let line = a:args[1]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header: 'uc1', len:10, type:'F'},
    \ #{header: 'uc2', len:10, type:'F'},
    \ #{header: 'uc3', len:10, type:'F'},
    \ #{header: 'uc4', len:10, type:'F'},
    \ #{header: 'uc5', len:10, type:'F'},
    \ #{header: 'uc6', len:10, type:'F'},
    \ #{header: 'uc7', len:10, type:'F'},
    \ #{header: 'uc8', len:10, type:'F'},
    \ ]]
endfunction

function s:CardOrtho1(args)
  let pos = a:args[0]
  let line = a:args[1]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header:  'fs1_s', len:10, type:'F'},
    \ #{header:  'fd1_s', len:10, type:'F'},
    \ #{header:  'dc1_s', len:10, type:'F'},
    \ #{header:  'vc1_s', len:10, type:'F'},
    \ #{header:  'lc1_s', len:10, type:'I'},
    \ #{header: 'oacs_s', len:10, type:'I'},
    \ #{header:   'lcfs', len:10, type:'I'},
    \ #{header:   'lcps', len:10, type:'I'},
    \ ]]
endfunction

function s:CardOrtho2(args)
  let pos = a:args[0]
  let line = a:args[1]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header:  'fs2_s', len:10, type:'F'},
    \ #{header:  'fd2_s', len:10, type:'F'},
    \ #{header:  'dc2_s', len:10, type:'F'},
    \ #{header:  'vc2_s', len:10, type:'F'},
    \ #{header:  'lc2_s', len:10, type:'I'},
    \ ]]
endfunction

function s:CardOrtho3(args)
  let pos = a:args[0]
  let line = a:args[1]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header:  'fs1_m', len:10, type:'F'},
    \ #{header:  'fd1_m', len:10, type:'F'},
    \ #{header:  'dc1_m', len:10, type:'F'},
    \ #{header:  'vc1_m', len:10, type:'F'},
    \ #{header:  'lc1_m', len:10, type:'I'},
    \ #{header: 'oacs_m', len:10, type:'I'},
    \ #{header:   'lcfm', len:10, type:'I'},
    \ #{header:   'lcpm', len:10, type:'I'},
    \ ]]
endfunction

function s:CardOrtho4(args)
  let pos = a:args[0]
  let line = a:args[1]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header:  'fs2_m', len:10, type:'F'},
    \ #{header:  'fd2_m', len:10, type:'F'},
    \ #{header:  'dc2_m', len:10, type:'F'},
    \ #{header:  'vc2_m', len:10, type:'F'},
    \ #{header:  'lc2_m', len:10, type:'I'},
    \ ]]
endfunction

function s:CardA(args)
  let pos = a:args[0]
  let line = a:args[1]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header:   'soft', len:10, type:'I'},
    \ #{header: 'sofscl', len:10, type:'F'},
    \ #{header: 'lcidab', len:10, type:'I'},
    \ #{header: 'maxpar', len:10, type:'F'},
    \ #{header:  'sbopt', len:10, type:'F'},
    \ #{header:  'depth', len:10, type:'I'},
    \ #{header:  'bsort', len:10, type:'I'},
    \ #{header: 'frcfrq', len:10, type:'I'},
    \ ]]
endfunction

function s:CardB(args)
  let pos = a:args[0]
  let line = a:args[1]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header: 'penmax', len:10, type:'F'},
    \ #{header: 'thkopt', len:10, type:'I'},
    \ #{header: 'shlthk', len:10, type:'I'},
    \ #{header:  'snlog', len:10, type:'I'},
    \ #{header:   'isym', len:10, type:'I'},
    \ #{header:  'i2d3d', len:10, type:'I'},
    \ #{header: 'sldthk', len:10, type:'F'},
    \ #{header: 'sldstf', len:10, type:'F'},
    \ ]]
endfunction

function s:CardC(args)
  let pos = a:args[0]
  let line = a:args[1]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header:    'igap', len:10, type:'I'},
    \ #{header:  'ignore', len:10, type:'I'},
    \ #{header:  'dprfac', len:10, type:'F'},
    \ #{header:  'dtstif', len:10, type:'F'},
    \ #{header:   'empty', len:10, type:'C'},
    \ #{header:   'empty', len:10, type:'C'},
    \ #{header:  'flangl', len:10, type:'F'},
    \ #{header: 'cid_rcf', len:10, type:'I'},
    \ ]]
endfunction

function s:CardD(args)
  let pos = a:args[0]
  let line = a:args[1]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header:   'q2tri', len:10, type:'I'},
    \ #{header:  'dtpchk', len:10, type:'F'},
    \ #{header:   'sfnbr', len:10, type:'F'},
    \ #{header:  'fnlscl', len:10, type:'F'},
    \ #{header:  'dnlscl', len:10, type:'F'},
    \ #{header:    'tcso', len:10, type:'I'},
    \ #{header:  'tiedid', len:10, type:'I'},
    \ #{header:  'shledg', len:10, type:'I'},
    \ ]]
endfunction

function s:CardE(args)
  let pos = a:args[0]
  let line = a:args[1]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header:  'sharec', len:10, type:'I'},
    \ #{header: 'cparam8', len:10, type:'I'},
    \ #{header:  'ipback', len:10, type:'I'},
    \ #{header:   'srnde', len:10, type:'I'},
    \ #{header:  'fricsf', len:10, type:'F'},
    \ #{header:    'icor', len:10, type:'I'},
    \ #{header:   'ftorq', len:10, type:'I'},
    \ #{header:  'region', len:10, type:'I'},
    \ ]]
endfunction

function s:CardF(args)
  let pos = a:args[0]
  let line = a:args[1]

  let s:lines += [line] 
  let s:layout += [[
    \ #{header:  'pstiff', len:10, type:'I'},
    \ #{header: 'ignroff', len:10, type:'I'},
    \ #{header:   'empty', len:10, type:'C'},
    \ #{header:   'fstol', len:10, type:'F'},
    \ #{header:  '2dbinr', len:10, type:'I'},
    \ #{header:  'ssftyp', len:10, type:'I'},
    \ ]]
endfunction

"-------------------------------------EOF---------------------------------------
