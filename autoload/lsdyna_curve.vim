"-------------------------------------BOF---------------------------------------
"
" Vim filetype plugin file
"
" Language:     LS-Dyna FE solver input file
" Maintainer:   Bartosz Gradzik <bartosz.gradzik@hotmail.com>
" Last Change:  27.08.2022
"
"-------------------------------------------------------------------------------

" used by Plot function
let s:cdo_count = 0
let s:ncurves = 1
let s:gp_plot = []
let s:gp_xy = []

"-------------------------------------------------------------------------------

function lsdyna_curve#Curve(what, range, line1, line2, bang, ...)

  "-----------------------------------------------------------------------------
  " Main curve function.
  "-----------------------------------------------------------------------------

  cclose

  let kw = lsdyna_parser#Keyword({})
  if kw.name !~? 'DEFINE_CURVE\(_TITLE\)\?\s*$'
    return
  endif
  call kw._Define_curve()
  call kw.Layout(kw)
  "call kw.SubParam()

  " set lines and offset to keyword local lines numbers
  let line1 = a:line1 - kw.FIRST
  let line2 = a:line2 - kw.FIRST
  if a:range == 0 " if no range take whole keyword
    let line1 = 0
    let line2 = kw.LAST - kw.FIRST
  endif

  if a:what ==? 'offset'
    if a:1 ==? 'offa' || a:2 ==? 'offo'  | call kw.SubParam() | endif
    call s:Offset([line1, line2] + a:000, kw)
  elseif a:what ==? 'scale'
    if a:1 ==? 'sfa' || a:2 ==? 'sfo'  | call kw.SubParam() | endif
    call s:Scale([line1, line2] + a:000, kw)
  elseif a:what ==? 'cut'
    call s:Cut([line1, line2] + a:000, kw)
  elseif a:what ==? 'resample'
    call s:Resample([line1, line2] + a:000, kw)
  elseif a:what ==? 'add'
    call s:Addpoint([line1, line2] + a:000, kw)
  elseif a:what ==? 'write'
    call kw.SubParam()
    call s:Write([line1, line2, a:bang] + a:000, kw)
    return
  elseif a:what ==? 'plot'
    call kw.SubParam()
    call s:Plot([line1, line2, a:bang], kw)
    return
  elseif a:what ==? 'format'
    call s:Format([line1, line2] + a:000, kw)
  endif

  " I must not delete 1st line so :cdo command does lost track of keyword
  " position !
  " call kw.Delete()
  " call kw.Write()

  call setline(kw.FIRST, kw.lines[0])
  silent execute kw.FIRST + 1 .. ',' .. kw.LAST .. 'delete _'
  call append(kw.FIRST, kw.lines[1:])

endfunction

"-------------------------------------------------------------------------------

def s:GetFormat(val: string): string

  #-----------------------------------------------------------------------------
  # Function to recognise format of number.
  #-----------------------------------------------------------------------------

  var type = val =~? 'e' ? 'e' : 'f'
  var precision = len(matchstr(val, "\\.\\zs\\d*"))
  return '%20.' .. precision .. type

enddef

"-------------------------------------------------------------------------------

def s:GetFormatLine(kw: dict<any>): list<string>

  #-----------------------------------------------------------------------------
  # Function to recognise format of datalines in 1st line.
  #-----------------------------------------------------------------------------

  var Split = function('lsdyna_common#Split')

  var xf = '%20.4g'
  var yf = '%20.4g'

  # look for first datapoint line to get format
  for l in range(kw.lines->len())
    if kw.layout[l][0].header ==? 'a1'
      var cols = kw.lines[l]->Split(kw.layout[l]->mapnew((_, val) => val.len))
      xf = cols[0]->GetFormat() 
      yf = cols[1]->GetFormat()
      break
    endif
  endfor

  return [xf, yf]

enddef

"-------------------------------------------------------------------------------

def s:GetXY(line1: number, line2: number, kw: dict<any>): list<any>

  #-----------------------------------------------------------------------------
  # Function to read abcissa and ordinate points from curve.
  #-----------------------------------------------------------------------------
 
  var Split = function('lsdyna_common#Split')

  var xy = []
  for l in range(line1, line2)
    var cols = kw.lines[l]->Split(kw.layout[l]->mapnew((_, val) => val.len))
    if kw.layout[l][0].header ==? 'a1'
      var x = cols[0]->str2float()
      var y = cols[1]->str2float()
      add(xy, [x, y])   
    endif
  endfor

  return xy

enddef

"-------------------------------------------------------------------------------

def s:SetXY(line1: number, line2: number, kw: dict<any>, xydata: list<any>, xForm = '%20.4g', yForm = '%20.4g')

  #-----------------------------------------------------------------------------
  # Function to set abcissa and ordinate points.
  #-----------------------------------------------------------------------------

  var format = xForm .. yForm
 
  # search for first xy point line
  var lineXY = 0
  for l in range(kw.lines->len())
    if kw.layout[l][0].header ==? 'a1'
      lineXY = l
      break
    endif
  endfor
  
  # lines range
  var start = max([line1, lineXY]) # 1st xy dataline or user selection
  var end = min([line2, len(kw.lines)]) # end of keyord or user selection

  # insert new xy datapoints
  kw.lines = kw.lines[ : start - 1] + xydata->mapnew((_, val) => printf(format, val[0], val[1])) + kw.lines[end + 1 : ]

enddef

"-------------------------------------------------------------------------------

def s:LinInterp(x: float, p1: list<float>, p2: list<float>): list<float>

  #-----------------------------------------------------------------------------
  # Linear interpolation for x between point1 & point2.
  #-----------------------------------------------------------------------------

  var y = p1[1] * ((x - p2[0]) / (p1[0] - p2[0]))
        + p2[1] * ((x - p1[0]) / (p2[0] - p1[0]))

  return [x, y]

enddef

"-------------------------------------------------------------------------------

def s:Scale(args: list<any>, kw: dict<any>)

  #-----------------------------------------------------------------------------
  # Function to scale abcissa and ordinate values on curve.
  #-----------------------------------------------------------------------------

  var Split = function('lsdyna_common#Split')
  var Print = function('lsdyna_common#Print')

  var line1 = args[0]
  var line2 = args[1]
  var sfa = args[2]->str2float()
  var sfo = args[3]->str2float()

  # if neccessary take SFA/SFO
  if args[2] ==? 'sfa' || args[3] ==? 'sfo'
    for l in range(kw.lines->len())
      if kw.layout[l][0].header ==? 'lcid'
        var colsLen = kw.layout[l]->mapnew((_, val) => val.len)
        var cols = kw.lines[l]->Split(colsLen)
        var colsRaw = kw.linesRaw[l]->Split(colsLen)
        if args[2] ==? 'sfa'
          sfa = cols[2]->str2float()
          sfo = sfo == 0.0 ? 1.0 : sfo
          colsRaw[2] = printf('%' .. kw.layout[l][2].len .. 's', 1.0)
        endif
        if args[3] ==? 'sfo'
          sfo = cols[3]->str2float()
          sfa = sfa == 0.0 ? 1.0 : sfa
          colsRaw[3] = printf('%' .. kw.layout[l][3].len .. 's', 1.0)
        endif
        kw.lines[l] = colsRaw->join('')->trim(' ', 2)
        break
      endif
    endfor
  endif

  # datapoint format
  var xyf = GetFormatLine(kw)

  # scale xy values
  var xy = s:GetXY(line1, line2, kw)
  for p in xy
    p[0] = p[0] * sfa
    p[1] = p[1] * sfo
  endfor
  s:SetXY(line1, line2, kw, xy, xyf[0], xyf[1])

enddef

"-------------------------------------------------------------------------------

def s:Offset(args: list<any>, kw: dict<any>)

  #-----------------------------------------------------------------------------
  # Function to offset abcissa and ordinate values on curve.
  #-----------------------------------------------------------------------------

  var Split = function('lsdyna_common#Split')
  var Print = function('lsdyna_common#Print')

  var line1 = args[0]
  var line2 = args[1]
  var offa = args[2]->str2float()
  var offo = args[3]->str2float()

  # if neccessary take OFFA/OFFO and set it to default
  if args[2] ==? 'offa' || args[3] ==? 'offo'
    for l in range(kw.lines->len())
      if kw.layout[l][0].header ==? 'lcid'
        var colsLen = kw.layout[l]->mapnew((_, val) => val.len)
        var cols = kw.lines[l]->Split(colsLen)
        var colsRaw = kw.linesRaw[l]->Split(colsLen)
        if args[2] ==? 'offa'
          offa = cols[4]->str2float()
          colsRaw[4] = printf('%' .. kw.layout[l][4].len .. 's', 0.0)
        endif
        if args[3] ==? 'offo'
          offo = cols[5]->str2float()
          colsRaw[5] = printf('%' .. kw.layout[l][5].len .. 's', 0.0)
        endif
        kw.lines[l] = colsRaw->join('')->trim(' ', 2)
        break
      endif
    endfor
  endif

  # datapoint format
  var xyf = GetFormatLine(kw)

  # offset xy values
  var xy = s:GetXY(line1, line2, kw)
  for p in xy
    p[0] = p[0] + offa
    p[1] = p[1] + offo
  endfor
  s:SetXY(line1, line2, kw, xy, xyf[0], xyf[1])

enddef

"-------------------------------------------------------------------------------

def s:CutXY(xy: list<list<float>>, x1: float, x2: float): list<list<float>>

  #-----------------------------------------------------------------------------
  # Curve function to cut curve.
  #-----------------------------------------------------------------------------

  # set default first and last index
  var pos1 = 0
  var pos2 = len(xy)

  # find first index
  for i in range(len(xy))
    if xy[i][0] >= x1
      pos1 = i
      break
    endif
  endfor

  # find last index
  for i in range(len(xy) - 1, 0, -1)
    if xy[i][0] <= x2
      pos2 = i
      break
    endif
  endfor

  # cut curve
  var newxy = xy[pos1 : pos2]

  # add interpolated first point
  if newxy[0][0] != x1
    insert(newxy, LinInterp(x1, newxy[0], newxy[1]))
  endif

  # add interpolated last point
  if newxy[-1][0] != x2
    add(newxy, LinInterp(x2, newxy[-2], newxy[-1]))
  endif

  return newxy

enddef


def s:Cut(args: list<any>, kw: dict<any>)

  #-----------------------------------------------------------------------------
  # Curve function to cut curve.
  #-----------------------------------------------------------------------------

  var line1 = args[0]
  var line2 = args[1]

  var xyf = GetFormatLine(kw)
  var xy = s:GetXY(line1, line2, kw)

  # unpack cut arguments
  var val = split(args[2], ':', 1)
  var val1 = empty(val[0]) ? xy[0][0]  : str2float(val[0])
  var val2 = empty(val[1]) ? xy[-1][0] : str2float(val[1])

  # set default first and last index
  var pos1 = 0
  var pos2 = len(xy)

  # find first index
  for i in range(len(xy))
    if xy[i][0] >= val1
      pos1 = i
      break
    endif
  endfor

  # find last index
  for i in range(len(xy) - 1, 0, -1)
    if xy[i][0] <= val2
      pos2 = i
      break
    endif
  endfor

  # cut curve
  xy = xy[pos1 : pos2]

  # add interpolated first point
  if xy[0][0] != val1
    insert(xy, s:LinInterp(val1, xy[0], xy[1]))
  endif

  # add interpolated last point
  if xy[-1][0] != val2
    add(xy, s:LinInterp(val2, xy[-2], xy[-1]))
  endif

  s:SetXY(line1, line2, kw, xy, xyf[0], xyf[1])

enddef

"-------------------------------------------------------------------------------

def s:Resample(args: list<any>, kw: dict<any>)

  #-----------------------------------------------------------------------------
  # Function to resample curve.
  #-----------------------------------------------------------------------------

  var line1 = args[0]
  var line2 = args[1]

  var xyf = GetFormatLine(kw)
  var xy = s:GetXY(line1, line2, kw)

  var step: float
  if args[2] ==? '-i'
    step = args[3]->str2float()
  elseif args[2] ==? '-p'
    step = (xy[-1][0] - xy[0][0]) / (str2nr(args[3]) - 1)
  else
    var arg  = args[2 : ]->join('')->split(':', 1)
    var x1   = empty(arg[0]) ? xy[0][0]  : str2float(arg[0])
    var x2   = empty(arg[1]) ? xy[-1][0] : str2float(arg[1])
    step = empty(arg[2]) ? 0 : str2float(arg[2])
    xy = s:CutXY(xy, x1, x2)
  endif

  # first point in new resample curve
  var newxy = [xy[0]]

  # variables used in while loop
  var start = 1
  var len = len(xy) - 1
  var x = xy[0][0] + step
  var last = xy[-1][0]
  var point: list<float>

  # interpolation loop
  var epsilon = step * 0.001 # accuracy of float comparison, 0.1% of step
  var end = last + epsilon
  while x < end

    # find two neighbour points for x value
    for i in range(start, len)
      #if (xy[i][0] >= x) # this sometimes have a problem with equal 2.00000000 =/= 2.00000001
      if (xy[i][0] > x || abs(xy[i][0] - x) < epsilon)
        # interpolate new value
        point = s:LinInterp(x, xy[i - 1], xy[i])
        # remember position to start from here in next loop
        start = i
        break
      endif

  endfor

    # add new point
    add(newxy, point)

    # increment x value by step
    x += step

  endwhile

  # save new curve
  s:SetXY(line1, line2, kw, newxy, xyf[0], xyf[1])

enddef

"-------------------------------------------------------------------------------

def s:Addpoint(args: list<any>, kw: dict<any>)

  #-----------------------------------------------------------------------------
  # Function to add a new point for x value.
  #-----------------------------------------------------------------------------

  var line1 = args[0]
  var line2 = args[1]
  var newx = args[2]->str2float()

  var xyf = GetFormatLine(kw)
  var xy = s:GetXY(line1, line2, kw)

  # do nothing if point in curve
  for point in xy
    if point[0] == newx
      return
    endif
  endfor

  # add point before 1st point
  if newx < xy[0][0]
    insert(xy, s:LinInterp(newx, xy[0], xy[1]))
  # add point after last point
  elseif newx > xy[-1][0]
    add(xy, s:LinInterp(newx, xy[-2], xy[-1]))
  # find place where to add new point
  else
    for i in range(len(xy))
      if xy[i][0] >= newx
          insert(xy, s:LinInterp(newx, xy[i - 1], xy[i]), i)
          break
      endif
    endfor
  endif

  # save new curve
  s:SetXY(line1, line2, kw, xy, xyf[0], xyf[1])

enddef

"-------------------------------------------------------------------------------

def s:Write(args: list<any>, kw: dict<any>)

  #-----------------------------------------------------------------------------
  # Write *DEFINE_CURVE points into xy file.
  #-----------------------------------------------------------------------------

  var line1 = args[0]
  var line2 = args[1]
  var bang  = args[2]
  var file  = args->get(3, expand('%') .. '_ID' .. kw.id .. '.crv')

  var xy = s:GetXY(line1, line2, kw)

  #-----------------------------------------------------------------------------
  # scale & offset curve values
  if !bang
    var Split = function('lsdyna_common#Split')
    var sfa: float
    var sfo: float
    var offa: float
    var offo: float
    for l in len(kw.lines)->range()
      if kw.layout[l][0].header ==? 'lcid'
        var cols = kw.lines[l]->Split(kw.layout[l]->mapnew((_, val) => val.len))
        sfa  = cols[2]->str2float()
        sfo  = cols[3]->str2float()
        offa = cols[4]->str2float()
        offo = cols[5]->str2float()
        sfa = sfa == 0.0 ? 1.0 : sfa
        sfo = sfo == 0.0 ? 1.0 : sfo
        break
      endif
    endfor
    for i in len(xy)->range()
      xy[i][0] = sfa * (xy[i][0] + offa)      
      xy[i][1] = sfo * (xy[i][1] + offo)      
    endfor
  endif

  #-----------------------------------------------------------------------------
  # write curve to file
  var strxy = []
  var title = empty(kw.title) ? 'No title' : kw.title
  add(strxy, 'XYDATA, ' .. kw.id .. ' - ' .. title)
  for point in xy
    add(strxy, printf('%20.6e %20.6e', point[0], point[1]))
  endfor
  add(strxy, 'ENDDATA')
  writefile(strxy, file, 'a')

enddef

"-------------------------------------------------------------------------------

def s:Plot(args: list<any>, kw: dict<any>)

  #-----------------------------------------------------------------------------
  # Plot selected *DEFINE_CURVE with GnuPlot.
  # Function writes gnuplot macro file and execut it.
  #
  # Example of macro:
  #   set title "myPlot"
  #   set xlabel "x"
  #   set ylabel "y"
  #   plot '-' using 1:2 title "myCurve1" with linespoints,
  #        '-' using 1:2 title "myCurve2" with linespoints
  #     0.0 0.0
  #     1.0 1.0
  #     2.0 1.0
  #   EOF
  #     0.0 0.0
  #     1.0 1.0
  #     2.0 1.0
  #   EOF
  #   pause mouse close
  #
  # Arguments:
  # - a:bang  : bang flag
  # - a:range : range selection flag
  # - a:line1 : first selected line
  # - a:line2 : last selected line
  # Return:
  # - None
  #-----------------------------------------------------------------------------

  # befor we start anything lets look for gnuplot
  if !filereadable(g:lsdynaPathGnuplot)
    echo 'File ' .. g:lsdynaPathGnuplot .. ' does not exist! Check g:lsdynaPathGnuplot variable.'
    return
  endif

  var line1 = args[0]
  var line2 = args[1]
  var bang  = args[2]

  var xy = s:GetXY(line1, line2, kw)

  #-----------------------------------------------------------------------------
  # scale & offset curve values
  if !bang
    var Split = function('lsdyna_common#Split')
    var sfa: float
    var sfo: float
    var offa: float
    var offo: float
    for l in len(kw.lines)->range()
      if kw.layout[l][0].header ==? 'lcid'
        var cols = kw.lines[l]->Split(kw.layout[l]->mapnew((_, val) => val.len))
        sfa  = cols[2]->str2float()
        sfo  = cols[3]->str2float()
        offa = cols[4]->str2float()
        offo = cols[5]->str2float()
        sfa = sfa == 0.0 ? 1.0 : sfa
        sfo = sfo == 0.0 ? 1.0 : sfo
        break
      endif
    endfor
    for i in len(xy)->range()
      xy[i][0] = sfa * (xy[i][0] + offa)      
      xy[i][1] = sfo * (xy[i][1] + offo)      
    endfor
  endif

  #-----------------------------------------------------------------------------
  # 1st function call
  if s:cdo_count == 0
    # g:lsdyna_command_line is set by autocommand CmdlineLeave
    s:ncurves = g:lsdyna_command_line =~? 'cdo ' ? getqflist()->len() : 1
    s:gp_plot = []
    s:gp_xy = []
  endif
  s:cdo_count += 1

  #-----------------------------------------------------------------------------
  # process DEFINE_CURVE entry
  var title = 'ID ' .. kw.id .. ' - ' .. substitute(kw.title, '_', '\\\\_', 'g')
  var style = len(xy) > 100 ? 'lines' : 'linespoints'
  if s:ncurves == 1
    s:gp_plot += ['"-" using 1:2 title "' .. title .. '" with ' .. style .. ' ls 1']
  else
    s:gp_plot += ['"-" using 1:2 title "' .. title .. '" with ' .. style]
  endif
  s:gp_xy += xy->mapnew((_, val) => printf('%20.8e%20.8e', val[0], val[1]))
  s:gp_xy += ['EOF']

  #-----------------------------------------------------------------------------
  # last execution of ':cdo' loop, write GNUPLOT macro file
  if s:cdo_count == s:ncurves

    # no variable is info for me it is 1st increment of ':cdo' loop
    s:cdo_count = 0

    # gnuplot macro file body
    var gp_macro = []
    gp_macro += ['set title "DEFINE\\_CURVE"']
    gp_macro += ['set xlabel "abscissa"']
    gp_macro += ['set ylabel "ordinate"']
    if s:ncurves == 1
      gp_macro += ['set style line 1 lt 1 lw 2.0 pt 1 ps 1.5 lc rgb "navy"']
    endif
    gp_macro += ['plot ' .. s:gp_plot->join(',')]
    gp_macro += s:gp_xy
    gp_macro += ['pause mouse close']

    # write gnuplot script fila to tmp file
    var gp_macro_file = tempname()
    writefile(gp_macro, gp_macro_file)

    # execute gnuplot
    var gnuplotCmd: string
    if !!has('win32') || !!has('win32')
      gnuplotCmd = '!start /b "' .. g:lsdynaPathGnuplot .. '" ' .. gp_macro_file
    elseif !!has('unix')
      gnuplotCmd = '! ' .. g:lsdynaPathGnuplot .. ' ' .. gp_macro_file
    endif
    silent execute gnuplotCmd

    # clean up
    # gnuplot needs some time to start and process macro file
    # I must not remove it before it ends
    sleep 2
    #execute ':! start ' .. gp_macro_file
    delete(gp_macro_file)

  endif

enddef

"-------------------------------------------------------------------------------

def s:Format(args: list<any>, kw: dict<any>)

  #-----------------------------------------------------------------------------
  # Function to convert number format in curve.
  #-----------------------------------------------------------------------------

  var line1 = args[0]
  var line2 = args[1]
  var xf = args[2]->GetFormat()
  var yf = args->get(3, args[2])->GetFormat()

  var xy = s:GetXY(line1, line2, kw)
  s:SetXY(line1, line2, kw, xy, xf, yf)

enddef

"-------------------------------------EOF---------------------------------------
