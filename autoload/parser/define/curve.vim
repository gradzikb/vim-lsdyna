"-------------------------------------BOF---------------------------------------
"
" Vim filetype plugin file
"
" Language:     VIM Script
" Filetype:     LS-Dyna FE solver input file
" Maintainer:   Bartosz Gradzik <bartosz.gradzik@hotmail.com>
" Last Change:  07.08.2022
"-------------------------------------------------------------------------------

"-------------------------------------------------------------------------------
"    CLASS
"-------------------------------------------------------------------------------

function! parser#define#curve#Define() dict

  "-----------------------------------------------------------------------------
  " Class:
  "   Represent *DEFINE_CURVE
  "-----------------------------------------------------------------------------

  let datalines = self.Datalines()

  "-----------------------------------------------------------------------------
  " members
  let self.id     = self.name =~? 'TITLE' ? datalines[2][0:9]->str2nr() : datalines[1][0:9]->str2nr()
  let self.title  = self.name =~? 'TITLE' ? datalines[1]->trim() : ''

  "-----------------------------------------------------------------------------
  " methods
  let self.Layout  = function('s:Layout')
  let self.Xy      = function('s:Xy')
  let self.XyWrite = function('s:XyWrite')

  "-----------------------------------------------------------------------------
  " get rid of members/methods you do not want to inherit
  call filter(self, 'v:key[0] != "_"')

  return [self]

endfunction

"-------------------------------------------------------------------------------
"    METHODS
"-------------------------------------------------------------------------------

function! s:Layout(self)

  "-----------------------------------------------------------------------------
  " Method:
  "   Set self.layout.                            
  "-----------------------------------------------------------------------------
 
  let s:layout = [[
    \ #{header:'kwname', len:80, type:'C'}
    \ ]]
  "-----------------------------------------------------------------------------
  " set cards list
  let s:cards = []
  if a:self.name =~? '_TITLE'
    let s:cards += [function('s:CardTitle')]
  endif
  let s:cards += [function('s:Card1')]
  let s:cards += [function('s:Card2')]
  "-----------------------------------------------------------------------------
  " main loop over datalines
  let dlnr = 0
  for i in range(1, a:self.lines->len()-1)
    if a:self.lines[i][0] == '$'
      call s:CardComment()
    else
      call call(s:cards->get(dlnr, function('s:Card2')), [])
      let dlnr += 1
    endif
  endfor
  let a:self.layout = s:layout

endfunction

function! s:Xy(args) dict

  "-----------------------------------------------------------------------------
  " Method:
  "   Create curve's point list representation.
  "   With empty a:arg sfa/sfo/offa/offo are used.
  " Arguments:
  "   args.sfa  (float) : abscissa scale factor (default 1.0)
  "   args.sfo  (float) : ordinate scale factor (default 1.0)
  "   args.offa (float) : abscissa offset value (default 0.0)
  "   args.offo (float) : ordinate offset value (default 0.0)
  " Returns:
  "   xy (list) = [[x1, y1], [x2, y2], [x3, y3], ... ]
  "-----------------------------------------------------------------------------

  let sfa  = a:args->get( 'sfa', self.Get(#{header: 'sfa', text:''}).text->str2float())
  let sfo  = a:args->get( 'sfo', self.Get(#{header: 'sfo', text:''}).text->str2float())
  let offa = a:args->get('offa', self.Get(#{header:'offa', text:''}).text->str2float())
  let offo = a:args->get('offo', self.Get(#{header:'offo', text:''}).text->str2float())
  let sfa = sfa == 0 ? 1.0 : sfa
  let sfo = sfo == 0 ? 1.0 : sfo

  let xylines = self.name =~# 'TITLE' ? self.Datalines()[3:] : self.Datalines()[2:]
  let xy = []
  for line in xylines
    let x = line =~? ',' ? line->split(',')[0] : line[:19]
    let y = line =~? ',' ? line->split(',')[1] : line[20:]
    let x = sfa*(x->str2float()+offa)
    let y = sfo*(y->str2float()+offo)
    call add(xy, [x, y])
  endfor

  return xy

endfunction

function! s:XyWrite(file, args) dict

  "-----------------------------------------------------------------------------
  " Method:
  "   Write curve object in HyperGraph XY data format
  " Arguments:
  "   a:file (string) : path to file where save curve
  "   a:arg  (dict)   : dict pass to self.Xy method
  " Returns:
  "   None
  "-----------------------------------------------------------------------------

  let dump = []
  let title = empty(self.title) ? 'No title' : self.title
  call add(dump, 'XYDATA, '.self.id.' - '.title)
  for point in self.Xy(a:args)
    call add(dump, printf('%20.6e %20.6e', point[0], point[1]))
  endfor
  call add(dump, 'ENDDATA')
  call writefile(dump, a:file, 'a')

endfunction

"-------------------------------------------------------------------------------
"    CARDS
"-------------------------------------------------------------------------------

function s:CardComment()
  let s:layout += [[
    \ #{header:'comment', len:80, type:'C'},
    \ ]]
endfunction

function s:CardTitle()
  let s:layout += [[
    \ #{header: 'title', len:80, type:'C'},
    \ ]]
endfunction

function s:Card1()
  let s:layout += [[
    \ #{header:  'lcid', len:10, type:'I'},
    \ #{header:  'sidr', len:10, type:'I'},
    \ #{header:   'sfa', len:10, type:'F'},
    \ #{header:   'sfo', len:10, type:'F'},
    \ #{header:  'offa', len:10, type:'F'},
    \ #{header:  'offo', len:10, type:'F'},
    \ #{header:'dattyp', len:10, type:'I'},
    \ #{header: 'lcint', len:10, type:'I'},
    \ ]]
endfunction

function s:Card2()
  let s:layout += [[
    \ #{header:'a1', len:20, type:'F'},
    \ #{header:'o1', len:20, type:'F'},
    \ ]]
endfunction


"-------------------------------------EOF---------------------------------------
