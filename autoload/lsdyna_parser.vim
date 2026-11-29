"-------------------------------------BOF---------------------------------------
"
" Vim filetype plugin file
"
" Language:     VIM Script
" Filetype:     LS-Dyna FE solver input file
" Maintainer:   Bartosz Gradzik <bartosz.gradzik@hotmail.com>
" Last Change:  6th of May 2017
"
" History of change:
"
" v1.0.0
"   - initial version
"
"-------------------------------------------------------------------------------

function! lsdyna_parser#Keyword(...)

  "-----------------------------------------------------------------------------
  " Keyword class.
  "
  " Create keyword object of any Ls-Dyna keyword in line {lnum} in buffer {bufnr}.
  " Used as abstract class for more specialized classes as part, section, ... .
  "
  " Constructor:
  "   let kword = lsdyna_keyword#Keyword(lnum[, bufnr])
  " Arguments:
  "   - lnum  : keyword line number
  "   - bufnr : buffer number
  "   - flags : not used anymore
  " Return:
  "   - dict : keyword class object
  " Members:
  "   - self.bufnr   : buffer number with kword
  "   - self.curcol  : column number, cursor position at parsing
  "   - self.curline : line number, cursor position at parsing
  "   - self.file    : file path name with kword
  "   - self.first   : kword 1st line number in file
  "   - self.hide    : status if the keyword is commented or not (0 - not commented, 1- commented)
  "   - self.id      : keyword id, set to 0, must be overwrite by child
  "   - self.last    : kword last line number in file
  "   - self.lines   : list with all kword lines, includes comments lines
  "   - self.lnum    : kword object poistion line for multi keywords case
  "   - self.name    : full kword name (*PART_INERTIA, *SECTION_SHELL_TITLE, ...)
  "   - self.title   : keyword title, set to empty string, must be overwrite by child
  "   - self.type    : kword type, substring of kword name after 1st '_' (INERTIA, SHELL_TITLE)
  "   - self.sel     : selection flag used by LsManager
  "   - self.layout  : keyword layout
  " Methods:
  "   - self.Comment()                 : comment kword body
  "   - self.Uncomment()               : uncomment kword body
  "   - self.Datalines()               : Return all datalines (remove comment lines from kword body)
  "   - self.Delete()                  : delete kword body from file
  "   - self.Encrypt()                 : encrypt kword body
  "   - self.Write()                   : write kword body into file
  "-----------------------------------------------------------------------------

  " collect function arguments
  let options = {}
  if type(a:1) == v:t_dict
    let options.lnum  = get(a:1,  'lnum',  line('.'))
    let options.bufnr = get(a:1, 'bufnr', bufnr('%'))
  else
    " backward compability
    let options.lnum  = a:1
    let options.bufnr = a:2
  endif

  " regular expression to find keyword name
  let re_kword = '^\(\'..g:lsdynaCommentString..'\)\?\*'
  " regular expression to find data line
  let re_dline = '^\(\'..g:lsdynaCommentString..'\)\?\([^$]\|$\)'

  " search() funciton used later change cursor position
  " save current cursor position so I can restore it later
  let save_cursor = getpos(".")
  let save_cursor[0] = bufnr('%')

  " set cursor on a:lnum in a:bufnr
  if options.bufnr != bufnr('%')
    execute 'noautocmd buffer' options.bufnr
  endif
  call cursor(options.lnum, 0)

  " class
  let kword = {}
  let kword.curline = options.lnum
  let kword.curcol  = virtcol('.')

  " find first and last kword line number in file
  " 1. look backward keyword name
  " 2. look forward next keyword name or end of the file
  " 3. look backward data line
  let lnum_start = search(re_kword,'bWcn')
  let next_kw = search(re_kword.'\|^-----BEGIN PGP', 'W')
  let next_kw = next_kw==0 ? line('$') : next_kw-1
  call cursor(next_kw, 0)
  let lnum_end = search(re_dline,'bWc')

  " class members
  let kword.id    = 0
  let kword.title = ''
  let kword.first = lnum_start
  let kword.FIRST = lnum_start
  let kword.last  = lnum_end
  let kword.LAST  = lnum_end
  let kword.lnum  = kword.first
  let kword.bufnr = options.bufnr
  let kword.file  = expand('%:p')
  let kword.hide  = getline(kword.first) =~? '^\'..g:lsdynaCommentString ? 1 : 0
  let kword.lines = getline(lnum_start, lnum_end)
  let kword.sel   = 0
  " remove comment prefix from all kword lines
  if kword.hide | call map(kword.lines, {idx, val -> val[len(g:lsdynaCommentString):] }) | endif
  let kword.name   = kword.lines[0]->trim()->toupper()
  let kword.type   = kword.name->split('_')[1:]->join('_')
  let kword.cardf  = [10,10,10,10,10,10,10,10]
  let kword.qftype = 'K'

  " class methods to operate on kword lines
  let kword.Qf                      = function('s:Qf')
  let kword.Omni                    = function('s:Omni')
  let kword.Comment                 = function('s:Comment')
  let kword.Datalines               = function('s:Datalines')
  let kword.Datalayout              = function('s:Datalayout')
  let kword.Delete                  = function('s:Delete')
  let kword.Encrypt                 = function('s:Encrypt')
  let kword.Write                   = function('s:Write')
  "let kword.GetText                 = function('s:GetText')
  let kword.SubParam                = function('s:SubParam')
  "let kword.Get                     = function('s:Get')
  "let kword.Set                     = function('s:Get')
  let kword.Layout                  = function('s:Layout')
  let kword.Header                  = function('s:Header')

  " keyword constructors
  let kword._Autodetect                  = function('s:Autodetect')
  let kword._Kword                       = function('parser#kword#Kword')

  let kword._Airbag_particle             = function('parser#airbag#particle#Airbag')
  let kword._Airbag_ref_geom             = function('parser#airbag#reference_geometry#Airbag')
  let kword._Airbag_shell_ref_geom       = function('parser#airbag#shell_reference_geometry#Airbag')
  let kword._Boundary_prescribed_motion  = function('parser#boundary#prescribed_motion#Boundary')
  let kword._Boundary_spc                = function('parser#boundary#spc#Boundary')
  let kword._Contact                     = function('parser#contact#contact#Contact')
  let kword._Contact_guided_cable        = function('parser#contact#guided_cable#Contact')
  let kword._Control_cpm                 = function('parser#control#cpm#Control')
  let kword._Control_contact             = function('parser#control#contact#Control')
  let kword._Control_output              = function('parser#control#output#Control')
  let kword._Control_shell               = function('parser#control#shell#Control')
  let kword._Control_solid               = function('parser#control#solid#Control')
  let kword._Control_termination         = function('parser#control#termination#Control')
  let kword._Control_timestep            = function('parser#control#timestep#Control')
  let kword._Control_bulk_visocsity      = function('parser#control#bulk_viscosity#Control')
  let kword._Constrained_nodal_rigid_body= function('parser#constrained#nodal_rigid_body#Constrained')
  let kword._Database                    = function('parser#database#database#Database')
  let kword._Database_binary             = function('parser#database#binary#Database')
  let kword._Database_cpm_sensor         = function('parser#database#cpm_sensor#Database')
  let kword._Database_cross_section      = function('parser#database#cross_section#Database')
  let kword._Database_history            = function('parser#database#history#Database')
  let kword._Define_coord                = function('parser#define#coordinate#Define')
  let kword._Define_cpm_vent             = function('parser#define#cpm_vent#Define')
  let kword._Define_curve                = function('parser#define#curve#Define')
  let kword._Define_friction             = function('parser#define#friction#Define')
  let kword._Define_function             = function('parser#define#function#Define')
  let kword._Define_function_tabulated   = function('parser#define#function_tabulated#Define')
  let kword._Define_trans                = function('parser#define#transformation#Define')
  let kword._Define_vector               = function('parser#define#vector#Define')
  let kword._Element_beam                = function('parser#element#beam#Beam')
  let kword._Element_discrete            = function('parser#element#discrete#Discrete')
  let kword._Element_seatbelt            = function('parser#element#seatbelt#Seatbelt')
  let kword._Element_shell               = function('parser#element#shell#Shell')
  let kword._Element_solid               = function('parser#element#solid#Solid')
  let kword._Element_mass                = function('parser#element#mass#Mass')
  let kword._Include                     = function('parser#include#include#Include')
  let kword._Include_path                = function('parser#include#path#Include')
  let kword._Load_node                   = function('parser#load#node#Load')
  let kword._Load_rigid_body             = function('parser#load#rigid_body#Load')
  let kword._Load_body                   = function('parser#load#body#Load')
  let kword._Mat                         = function('parser#mat#mat#Mat')
  let kword._Mat_rigid                   = function('parser#mat#rigid#Mat')
  let kword._Mat_elastic                 = function('parser#mat#elastic#Mat')
  let kword._Mat_null                    = function('parser#mat#null#Mat')
  let kword._Mat_piecewise               = function('parser#mat#piecewise#Mat')
  let kword._Mat_spring_muscle           = function('parser#mat#spring_muscle#Mat')
  let kword._Node                        = function('parser#node#node#Node')
  let kword._Node_Transform              = function('parser#node#transform#Transform')
  let kword._Parameter                   = function('parser#parameter#parameter#Parameter')
  let kword._Parameter_expr              = function('parser#parameter#expression#Parameter')
  let kword._Part                        = function('parser#part#part#Part')
  let kword._Part_anneal                 = function('parser#part#anneal#Part')
  let kword._Part_duplicate              = function('parser#part#duplicate#Part')
  let kword._Part_move                   = function('parser#part#move#Part')
  let kword._Part_sensor                 = function('parser#part#sensor#Part')
  let kword._Section_beam                = function('parser#section#beam#Section')
  let kword._Section_discrete            = function('parser#section#discrete#Section')
  let kword._Section_seatbelt            = function('parser#section#seatbelt#Section')
  let kword._Section_shell               = function('parser#section#shell#Section')
  let kword._Section_solid               = function('parser#section#solid#Section')
  let kword._Sensor                      = function('parser#sensor#sensor#Sensor')
  let kword._Set                         = function('parser#set#set#Set')

  " restore original cursor position
  execute 'noautocmd buffer ' . save_cursor[0]
  call setpos('.', save_cursor)

  return kword

endfunction

"-------------------------------------------------------------------------------

function! s:Autodetect() dict
  if self.name =~? '^*PART_SENSOR'
    return self._Part_sensor()
  elseif self.name =~? '^*PART_ANNEAL'
    return self._Part_anneal()
  elseif self.name =~? '^*PART_DUPLICATE'
    return self._Part_duplicate()
  elseif self.name =~? '^*PART_MOVE'
    return self._Part_move()
  elseif self.name =~? '^*PART'
    return self._Part()
  "-----------------------------------------------------------------------------
  elseif self.name =~? '^*SECTION_DISCRETE'
    return self._Section_discrete()
  elseif self.name =~? '^*SECTION_SEATBELT'
    return self._Section_seatbelt()
  elseif self.name =~? '^*SECTION_BEAM'
    return self._Section_beam()
  elseif self.name =~? '^*SECTION_SOLID'
    return self._Section_solid()
  elseif self.name =~? '^*SECTION_SHELL'
    return self._Section_shell()
  "elseif self.name =~? '^*SECTION'
  "  return self._Section()
  "-----------------------------------------------------------------------------
  elseif self.name =~? '^*MAT_RIGID'
    return self._Mat_rigid()
  elseif self.name =~? '^*MAT_NULL'
    return self._Mat_null()
  elseif self.name =~? '^*MAT_ELASTIC'
    return self._Mat_elastic()
  elseif self.name =~? '^*MAT_PIECEWISE_LINEAR_PLASTICITY'
    return self._Mat_piecewise()
  elseif self.name =~? '^*MAT_SPRING_MUSCLE'
    return self._Mat_spring_muscle()
  elseif self.name =~? '^*MAT'
    return self._Mat()
  "-----------------------------------------------------------------------------
  elseif self.name =~? '^*SET'
    return self._Set()
  "-----------------------------------------------------------------------------
  elseif self.name =~? '^*DEFINE_CURVE'
    return self._Define_curve()
  elseif self.name =~? '^*DEFINE_COORDINATE'
    return self._Define_coord()
  elseif self.name =~? '^*DEFINE_TRANSFORMATION'
    return self._Define_trans()
  elseif self.name =~? '^*DEFINE_VECTOR'
    return self._Define_vector()
  elseif self.name =~? '^*DEFINE_FRICTION'
    return self._Define_friction()
  elseif self.name =~? '^*DEFINE_CPM_VENT'
    return self._Define_cpm_vent()
  elseif self.name =~? '^*DEFINE_FUNCTION_TABULATED'
    return self._Define_function_tabulated()
  elseif self.name =~? '^*DEFINE_FUNCTION'
    return self._Define_function()
  "-----------------------------------------------------------------------------
  elseif self.name =~? '^*CONTACT_GUIDED_CABLE'
    return self._Contact_guided_cable()
  elseif self.name =~? '^*CONTACT'
    return self._Contact()
  "-----------------------------------------------------------------------------
  elseif self.name =~? '^*CONSTRAINED_NODAL_RIGID_BODY'
    return self._Constrained_nodal_rigid_body()
  "-----------------------------------------------------------------------------
  elseif self.name =~? '^*PARAMETER_EXPRESSION'
    return self._Parameter_expr()
  elseif self.name =~? '^*PARAMETER'
    return self._Parameter()
  "-----------------------------------------------------------------------------
  elseif self.name =~? '^*INCLUDE_PATH'
    return self._Include_path()
  elseif self.name =~? '^*INCLUDE'
    return self._Include()
  "-----------------------------------------------------------------------------
  elseif self.name =~? '^*NODE_TRANSFORM'
    return self._Node_Transform()
  elseif self.name =~? '^*NODE\s*\($\|[%+]\)'
    return self._Node()
  "-----------------------------------------------------------------------------
  elseif self.name =~? '^*DATABASE_CROSS_SECTION'
    return self._Database_cross_section()
  elseif self.name =~? '^*DATABASE_CPM_SENSOR'
    return self._Database_cpm_sensor()
  elseif self.name =~? '^*DATABASE_BINARY'
    return self._Database_binary()
  elseif self.name =~? '^*DATABASE_HISTORY'
    return self._Database_history()
  elseif self.name =~? '^*DATABASE'
    return self._Database()
  "-----------------------------------------------------------------------------
  elseif self.name =~? '^*SENSOR'
    return self._Sensor()
  "elseif self.name =~? '^*SENSOR_CONTROL'
  "  return self._Sensor_control()
  "elseif self.name =~? '^*SENSOR_DEFINE_FUNCTION'
  "  return self._Sensor_define_function()
  "elseif self.name =~? '^*SENSOR_SWITCH_CALC-LOGIC'
  "  return self._Sensor_switch_calc_logic()
  "elseif self.name =~? '^*SENSOR_SWITCH_SHELL_TO_VENT'
  "  return self._Sensor_switch_shell_to_vent()
  "elseif self.name =~? '^*SENSOR_SWITCH'
  "  return self._Sensor_switch()
  "elseif self.name =~? '^*SENSOR_DEFINE_NODE'
  "  return self._Sensor_define_node()
  "elseif self.name =~? '^*SENSOR_DEFINE_MISC'
  "  return self._Sensor_define_misc()
  "elseif self.name =~? '^*SENSOR_CPM_AIRBAG'
  "  return self._Sensor_cpm_airbag()
  "elseif self.name =~? '^*SENSOR_DEFINE_CALC-MATH'
  "  return self._Sensor_define_calc_math()
  "elseif self.name =~? '^*SENSOR_DEFINE_ELEMENT'
  "  return self._Sensor_define_element()
  "elseif self.name =~? '^*SENSOR_DEFINE_FORCE'
  "  return self._Sensor_define_force()
  "-----------------------------------------------------------------------------
  elseif self.name =~? '^*ELEMENT_SHELL'
    return self._Element_shell()
  elseif self.name =~? '^*ELEMENT_SEATBELT'
    return self._Element_seatbelt()
  elseif self.name =~? '^*ELEMENT_DISCRETE'
    return self._Element_discrete()
  elseif self.name =~? '^*ELEMENT_SOLID'
    return self._Element_solid()
  elseif self.name =~? '^*ELEMENT_BEAM'
    return self._Element_beam()
  elseif self.name =~? '^*ELEMENT_MASS'
    return self._Element_mass()
  "-----------------------------------------------------------------------------
  elseif self.name =~? '^*LOAD_NODE'
    return self._Load_node()
  elseif self.name =~? '^*LOAD_RIGID_BODY'
    return self._Load_rigid_body()
  elseif self.name =~? '^*LOAD_BODY'
    return self._Load_body()
  "-----------------------------------------------------------------------------
  elseif self.name =~? '^*AIRBAG_PARTICLE'
    return self._Airbag_particle()
  elseif self.name =~? '^*AIRBAG_REFERENCE_GEOMETRY'
    return self._Airbag_ref_geom()
  elseif self.name =~? '^*AIRBAG_SHELL_REFERENCE_GEOMETRY'
    return self._Airbag_shell_ref_geom()
  "-----------------------------------------------------------------------------
  elseif self.name =~? '^*BOUNDARY_PRESCRIBED_MOTION'
    return self._Boundary_prescribed_motion()
  elseif self.name =~? '^*BOUNDARY_SPC'
    return self._Boundary_spc()
  "-----------------------------------------------------------------------------
  elseif self.name =~? '^*CONTROL_TERMINATION'
    return self._Control_termination()
  elseif self.name =~? '^*CONTROL_TIMESTEP'
    return self._Control_timestep()
  elseif self.name =~? '^*CONTROL_OUTPUT'
    return self._Control_output()
  elseif self.name =~? '^*CONTROL_SHELL'
    return self._Control_shell()
  elseif self.name =~? '^*CONTROL_SOLID'
    return self._Control_solid()
  elseif self.name =~? '^*CONTROL_CONTACT'
    return self._Control_contact()
  elseif self.name =~? '^*CONTROL_CPM'
    return self._Control_cpm()
  elseif self.name =~? '^*CONTROL_BULK_VISCOSITY'
    return self._Control_bulk_visocsity()
  else
    return self._Kword()
  endif
endfunction

"-------------------------------------------------------------------------------

"function s:Get(options) dict
"
"  "-----------------------------------------------------------------------------
"  " Function to get various information about specific row and column position
"  " in keyword.
"  "
"  " Arguments:
"  "   - a:options dict with keys:
"  "     - 'rownr'     : dataline number in keyword
"  "                     count from 1 (line with kword name)
"  "                     if missing or 0 current cursor position is used
"  "     - 'colnr'     : lsdyna column number in line
"  "                     count from 1 
"  "                     if missing or 0 current cursor position is used
"  "     - 'header'    : field header
"  "                     if used rownr & colnr are ignored
"  "     - 'text'      : field value
"  "                     if empty field value is return
"  "     - 'textrow'   : dataline for rownr
"  "     - 'rowlist'   : textrow in list format
"  "
"  " Examples:
"  "   - get field text for 2rd line and 4th column
"  "       let value = self.Get(#{rownr:2, colnr:4, text:''}).text
"  "   - get field value under the cursor
"  "       let value = self.Get(#{rownr:0, colnr:0, text:''}).text
"  "       let value = self.Get(#{text:''}).text
"  "   - get header for 3rd line and 7th column
"  "       let header = self.Get(#{rownr:3, colnr:7, header:''}).header
"  "   - get value for 'sfa' header
"  "       let sfa = self.Get(#{header:'sfa', text:''}).text
"  "   - get value & header under the cursor
"  "       let field = self.Get(#{header:'', text:''})
"  "       let val = field.text
"  "       let head = field.header
"  "   - set text field for titile header
"  "       call self.Set(#{header:'titile', text:'newTitle'})
"  "   - set new ordinate offset and get new line
"  "       let newLine = self.Set(#{'offa', text:'5.0', textrow:''}).textrow
"  "   - set new value for field under cursor
"  "       call self.Set(#{text:'-1.0'})
"  "   - set new value for 4th row and 6th column
"  "       call self.Set(#{rownr:4, colnr:6, text:'2'})
"  "     
"  "-----------------------------------------------------------------------------
"
"  "set input data
"  let options = {} 
"
"  "-----------------------------------------------------------------------------
"  " options.header
"  " if used find rownr and colnr and call the function once again
"
"  "let options.header  = get(a:options, 'header', '')
"
"  "if a:options->has_key('header') && !empty(a:options.header)
"  "  for row in range(self.Layout()->len())
"  "    for col in range(self.Layout(row)->len())
"  "      if self.Layout(row,col).header ==? options.header
"  "        "let opt = {}
"  "        let options = a:options
"  "        let options.rownr  = row+1
"  "        let options.colnr  = col+1
"  "        let options.header = ''
"  "        return self.Get(options) 
"  "      endif
"  "    endfor
"  "  endfor
"  "  return a:options
"  "endif
"
"  "-----------------------------------------------------------------------------
"  " options.rownr
"  " set lsdyna dataline number in current keyword, keyword name line count as 0
"
"  if !a:options->has_key('rownr')
"    " rownr not set, use current cursor position
"    " calc as number of datalines bewteen 1st line and current line
"    let options.rownr = self.lines[0:self.curline-self.first]->filter({_,val->val[0]!='$'})->len()
"  else
"    let type = a:options.rownr->type()
"    " rownnr=0 --> cursor position
"    if type == v:t_number && a:options.rownr == 0
"      let options.rownr = self.lines[0:self.curline-self.first]->filter({_,val->val[0]!='$'})->len()
"    " rownr=1,2,3... --> use explicit value
"    elseif type == v:t_number && a:options.rownr > 0
"      let options.rownr = a:options.rownr
"    " rownr='','0' --> cursor position
"    elseif type == v:t_string && a:options.rownr !~? '\.' && a:options.rownr->str2nr()==0
"      let options.rownr = self.lines[0:self.curline-self.first]->filter({_,val->val[0]!='$'})->len()
"    " rownr='1','2','3' --> cursor position
"    elseif type == v:t_string && a:options.rownr !~? '\.' && a:options.rownr->str2nr()>0
"      let options.rownr = a:options.rownr->str2nr()
"    "rownr='.+1'
"    elseif type == v:t_string && a:options.rownr =~? '\.'
"      let cursor = self.lines[0:self.curline-self.first]->filter({_,val->val[0]!='$'})->len()
"      let offset = a:options.rownr->substitute('\.', '', 'g')->str2nr()  
"      let options.rownr = cursor+offset
"    endif
"  endif
"  let options.rownr -= 1 " decreas so index starts from 0
"
"  "-----------------------------------------------------------------------------
"  " options.textrow
"  " whole dataline for specific rownr
"  let options.textrow = self.Datalines()[options.rownr]
"
"  "-----------------------------------------------------------------------------
"  " options.colnr
"  " set lsdyna column number in dataline, count from 0
"
"  " explicit definition
"  if a:options->has_key('colnr') && a:options.colnr > 0
"    let options.colnr = a:options.colnr-1
"  " find base on cursor position
"  else
"    " free format
"    if s:IsFreeFormat(options.textrow)
"      " lsdyna column number is number of ',' (!ignore ',' between '()') in
"      " text between begining of line and my current cursor position
"      let options.colnr = 0
"      let nbracket = 0
"      for char in options.textrow[:self.curcol]->split('\zs')
"        if char == '('
"          let nbracket += 1
"        elseif char == ')'
"          let nbracket -= 1
"        elseif char == ',' && nbracket == 0
"          let options.colnr += 1
"        endif
"      endfor
"    " fixed format
"    else
"      let options.colnr = 0
"      let lennr = 0
"      for item in self.Layout(options.rownr)
"        let lennr += item.len
"        if self.curcol <= lennr
"          break
"        endif
"        let options.colnr += 1
"      endfor
"    endif
"  endif
"
"  "-----------------------------------------------------------------------------
"  " set row list
"
"  let rowlist = []
"  " free format line
"  if s:IsFreeFormat(options.textrow)
"    let layout = self.Layout(options.rownr)
"    for i in range(layout->len())
"      let rowlist += [options.textrow->split(',')->get(i, '')->trim()->printf('%'..layout[i].len..'s')]
"    endfor      
"  " fixed format line
"  else
"    let start = 0
"    for layout in self.Layout(options.rownr)
"      let rowlist += [options.textrow->strpart(start, layout.len)->printf('%'..layout.len..'s')]
"      let start += layout.len
"    endfor 
"  endif
"
"  "-----------------------------------------------------------------------------
"  let output = {}
"  if a:options->has_key('colnr')
"    let output.colnr = options.colnr+1
"  endif
"  if a:options->has_key('rownr')
"    let output.rownr = options.rownr+1
"  endif
"  if a:options->has_key('textrow')
"    let output.textrow = options.textrow
"  endif
"  if a:options->has_key('rowlist')
"    let output.rowlist = rowlist
"  endif
"  if a:options->has_key('text')
"    let output.text = rowlist->get(options.colnr, '')
"  endif
"  if a:options->has_key('format')
"    let output.format = self.Layout(options.rownr,options.colnr).format
"  endif
"  if a:options->has_key('header')
"    let output.header = self.Layout(options.rownr,options.colnr).header
"  endif
"
"  return output
"
"endfunction

"-------------------------------------------------------------------------------

function! s:Write(...) dict
  let lnum = a:0 == 0 ? self.FIRST-1 : a:1
  call append(lnum, self.lines)
endfunction

"-------------------------------------------------------------------------------

function! s:Delete(...) dict
  execute 'silent ' .. self.FIRST .. ',' .. self.LAST .. 'delete _'
endfunction

"-------------------------------------------------------------------------------

function! s:Comment(prefix) dict
  call map(self.lines, 'a:prefix .. v:val')
endfunction

"-------------------------------------------------------------------------------

function! s:Datalines() dict
  return filter(copy(self.lines), 'v:val[0] != "$"')
endfunction

function! s:Datalayout() dict
  return self.layout->copy()->filter({idx,val->val[0].header!='comment'})
endfunction

"-------------------------------------------------------------------------------

function! s:Encrypt(lvl, vendor_date='', vendor_comment='') dict

  " only kword datalines
  let datalines = self.Datalines()

  " update curve datelines to protect against ls-dyna bug
  if self.name =~? '^*DEFINE_CURVE$' || self.name =~? '^*DEFINE_CURVE_TITLE$'
    let datalines = lsdyna_encryption#DefineCurve(datalines)
  endif

  " split into open and encrypt lines
  let lines_open = a:lvl == 0 ? [] : datalines[: a:lvl-1]
  let lines_encrypt = datalines[a:lvl : ]

  " add vendor block
  if !empty(a:vendor_date)
    let lines_encrypt += lsdyna_encryption#VendorBlock(a:vendor_date, a:vendor_comment)
  endif

  " encrypt
  let lines_encrypt = lsdyna_encryption#Encrypt(lines_encrypt)
  let self.lines = extend(lines_open, lines_encrypt)
  return self.lines

endfunction

"-------------------------------------------------------------------------------

function! s:Header() dict
  let self.lines = self.Datalines()
  let layout = self.layout->copy()->filter({idx,val->val[0].header!='comment'})
  let lines = [self.name]
  let textold = ''
  for i in range(1, self.lines->len()-1)
    let text = ''
    for col in layout[i]
      let text ..= col.header->printf('%'..col.len..'s')
    endfor
    let text = '$#'..text[2:]
    " do not add header if line is the same
    if text !=? textold
      call add(lines, text)
      let textold = text
    endif
    call add(lines, self.lines[i])
  endfor
  let self.lines = lines
endfunction

"-------------------------------------------------------------------------------

"function! s:IsFreeFormat(line) abort
"
"  if a:line =~? '[<>]'
"    return 1
"  elseif a:line =~? ',' && a:line !~? '[()]'
"    return 1
"  endif
"  return 0
"
"endfunction

"-------------------------------------------------------------------------------

function! s:SubParam(...) dict

  "-----------------------------------------------------------------------------
  " Method:
  "   Substitute parameters with their values in all keyword lines.
  "-----------------------------------------------------------------------------

  let Split = function('lsdyna_common#Split')
  let Print = function('lsdyna_common#Print')
  let Join  = function('lsdyna_common#Join')
  let Eval  = function('lsdyna_parameter#Eval')
  let firstParam = v:true

  let self.linesRaw = copy(self.lines)
  for l in range(self.lines->len())

    " skip comment line
    if self.lines[l][0] == '$'
      continue
    endif  

    " dataline with parameter in it
    if self.lines[l] =~? '[&<]'

      " parameter list is created when first parameter is find in keyword body
      if firstParam
        if !has_key(self, 'layout')
          call self.Layout(self)
        endif
        let g:lsdyna_manager_parameters = {}
        let qfid = lsdyna_vimgrep#Vimgrep('parameter', {})
        let params = getqflist({'id':qfid, 'items':''}).items
        call map(params, {_, kword->lsdyna_parser#Keyword({'lnum':kword.lnum, 'bufnr':kword.bufnr})._Autodetect()})
        " vimgrep on *PARAMETERS add new quickfix to the list and I would like
        " stay on orginal one so I set older list as current
        silent! colder
        let firstParam = v:false
      endif

      " loop over ls-dyna columns in current line and if parameter find
      " substitute with value
      let lenCols = self.layout[l]->mapnew({_, val->val.len})
      let cols = self.lines[l]->Split(lenCols)
      for c in len(cols)->range()
        if cols[c] =~? '[&<]'
          let cols[c] = Eval(cols[c])->Print(self.layout[l][c])
        endif
      endfor
      let self.lines[l] = cols->Join(lenCols)

    endif

  endfor

  return self

endfunction

"-------------------------------------------------------------------------------

function! s:Layout(self)

  "-----------------------------------------------------------------------------
  " Method:
  "   Set default layout for any keyword. Will be used by all keywords unless
  "   will be overwrite by keyword object.
  "-----------------------------------------------------------------------------

  if has_key(a:self, 'layout')
    return a:self.layout
  endif

  let layout = [[
    \ #{header:'kwname', len:80, type:'C'}
    \ ]]
  for line in a:self.lines[1:]
    if line[0] == '$'
      let layout += [[
        \ #{header:'comment', len:80, type:'C'},
        \ ]]
    else
      let layout += [[
        \ #{header:'col1', len:10, type:'F'},
        \ #{header:'col2', len:10, type:'F'},
        \ #{header:'col3', len:10, type:'F'},
        \ #{header:'col4', len:10, type:'F'},
        \ #{header:'col5', len:10, type:'F'},
        \ #{header:'col6', len:10, type:'F'},
        \ #{header:'col7', len:10, type:'F'},
        \ #{header:'col8', len:10, type:'F'},
        \ ]]
    endif
  endfor

  let a:self.layout = layout

  return layout

endfunction

"-------------------------------------------------------------------------------

function! s:Qf() dict

  "-----------------------------------------------------------------------------
  " Method:
  "   Convert keyword object to quickfix item.
  " Returns:
  "   Quickfix list item (:help setqflist()).
  "-----------------------------------------------------------------------------

  let qf = {}
  let qf.bufnr = self.bufnr
  let qf.lnum  = self.lnum
  let qf.col   = 1
  let qf.type  = self.qftype
  let qftext = self->copy()
  call filter(qftext, 'type(v:val) != v:t_func') 
  call remove(qftext, 'lines')
  if has_key(qftext, 'layout')
    call remove(qftext, 'layout')
  endif
  let qf.text  = qftext->string()

  return qf

endfunction

"-------------------------------------------------------------------------------

function! s:Omni() dict

  "-----------------------------------------------------------------------------
  " Method:
  "   Generate omni complete item base on kword.
  " Returns:
  "   Quickfix list item (:help complete-items).
  "-----------------------------------------------------------------------------

  let item = {}
  let item.word = printf("%10s", self.id)
  let item.menu = self.title
  let item.dup  = 1

  return item

endfunction

"-------------------------------------EOF---------------------------------------
