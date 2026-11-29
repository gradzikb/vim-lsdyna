"-------------------------------------BOF---------------------------------------
"
" Vim filetype plugin file
"
" Language:     VIM Script
" Filetype:     LS-Dyna FE solver input file
" Maintainer:   Bartosz Gradzik <bartosz.gradzik@hotmail.com>
" Last Change:  15.08.2022
"-------------------------------------------------------------------------------

"-------------------------------------------------------------------------------

def lsdyna_common#Split(line: string, layout: list<number>): list<string>

  var row = []

  # fixed line format
  if stridx(line, ',') == -1
    var beg = 0
    for len in layout  
      var substr = strpart(line, beg, len)
      if empty(substr)
        substr = repeat(' ', len)
      endif
      add(row, substr)
      beg += len
    endfor
  # free line format
  else
    var col = ''
    var nbracket = 0
    for char in line->substitute('\s', '', 'g')->split('\zs')
      if char == '('
        nbracket += 1
      elseif char == ')'
        nbracket -= 1
      elseif char == ',' && nbracket == 0
        add(row, col)
        col = ''
        continue
      endif
      col ..= char
    endfor
    add(row, col) # add last column
  endif

  return row

enddef

"-------------------------------------------------------------------------------

def lsdyna_common#Print(val: any, layout: dict<any>): string

  var strf: string

  if layout.type ==? 'I'
    # number -> number
    if type(val) == v:t_number
      strf = val->printf('%' .. layout.len .. 'd')
    # float ->number
    elseif type(val) == v:t_float
      strf = val->float2nr()->printf('%' .. layout.len .. '.d')
    elseif type(val) == v:t_string
    # string -> number
      strf = val->str2nr()->printf('%' .. layout.len .. 'd')
    endif
  elseif layout.type ==? 'F'
    # number -> float
    if type(val) == v:t_number
      strf = val->printf('%' .. layout.len .. '.4g')
    # float -> float
    elseif type(val) == v:t_float
      strf = val->printf('%' .. layout.len .. '.4g')
    elseif type(val) == v:t_string
    # string -> float
      strf = val->str2float()->printf('%' .. layout.len .. '.4g')
    endif
  elseif layout.type ==? 'C'
    # number/float/string -> string
    strf = val->printf('%' .. layout.len .. 's')
  endif
  return strf

enddef

"-------------------------------------------------------------------------------

def lsdyna_common#Join(list: list<string>, layout: list<number>): string

  var text = ''
  for i in list->len()->range()
    text ..= list[i]->trim()->printf('%' .. layout[i] .. 's')
  endfor

  return text->trim(' ', 2)

enddef

"-------------------------------------------------------------------------------

def lsdyna_common#LayoutGet(l: list<dict<any>>, key: string): list<any>
  return l->mapnew((_, val) => val[key])
enddef

"-------------------------------------------------------------------------------

def lsdyna_common#Get(line: string, what: any, layout: dict<any>): string
  
  var str = ''

  var cols = line->lsdyna_common#Split(layout->mapnew((_, val) => val.len))
  if type(what) == v:t_number
    str = cols->get(what, '')  
  else
    for c in len(cols)->range()
      if layout[c].header ==? what
        str = cols[c]
      endif
      break
    endfor
  endif
 
  return str

enddef

"-------------------------------------------------------------------------------

def lsdyna_common#Has_key(layout: list<any>, key: string): number
  
  var idx = -1
  for c in len(layout)->range()
    if layout[c].header ==? key
      idx = c 
    break
    endif
  endfor
 
  return idx

enddef

"-------------------------------------EOF---------------------------------------
