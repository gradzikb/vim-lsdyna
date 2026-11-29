"-------------------------------------BOF---------------------------------------
"
" Vim filetype plugin file
"
" Language:     LS-Dyna FE solver input file
" Maintainer:   Bartosz Gradzik <bartosz.gradzik@hotmail.com>
" Last Change:  7th of January 2021
" Version:      2.0.0
"-------------------------------------------------------------------------------

" source guard
if exists("b:did_ftplugin") | finish | endif
let b:did_ftplugin = 1

" compatibility option
let s:cpo_save = &cpo
set cpo&vim

"-------------------------------------------------------------------------------
"    GLOBAL VARIABLES
"-------------------------------------------------------------------------------

" path to PRIMER
if !exists("g:lsdynaPathPreProc")
  let g:lsdynaPathPreProc = 'C:\app\oasys\v20.1_x64\primer20_1_x64.exe'
endif
" path to Acrobat Reader exe file, used with :LsManual
if !exists("g:lsdynaPathAcrobat")
  "let g:lsdynaPathAcrobat = 'C:\Program Files (x86)\Adobe\Acrobat Reader DC\Reader\AcroRd32.exe'
  let g:lsdynaPathAcrobat = 'C:\Program Files\Adobe\Acrobat DC\Acrobat\Acrobat.exe'
endif
" path to gnuplot exe file
if !exists("g:lsdynaPathGnuplot")
  let g:lsdynaPathGnuplot = expand('<sfile>:p:h:h')..'\software\gnuplot506-win64-mingw\bin\gnuplot.exe'
endif
" command used for encryption
if !exists("g:lsdynaEncryptComment")
  "let g:lsdynaEncryptComment = ''
  let g:lsdynaEncryptComment = 'Vendor ZF-Lifetec.'
endif
if !exists("g:lsdynaEncryptCommand")
  let g:lsdynaEncryptCommand = 'gpg --encrypt --armor --rfc2440 --trust-model always --textmode --cipher-algo AES --compress-algo 0 --recipient LSTC'
endif
" completion keywords library
let b:lsdynaLibKeywordsPath = expand('<sfile>:p:h:h')..'/keywords/'
if exists('g:lsdynaLibKeywordsPath')
  let b:lsdynaLibKeywordsPath = b:lsdynaLibKeywordsPath..','..g:lsdynaLibKeywordsPath
endif
let b:lsdynaLibKeywords = lsdyna_complete#libKeywords(b:lsdynaLibKeywordsPath)
" path to directory with Ls-Dyna Manual PDF files
let g:lsdynaPathManual = expand('<sfile>:p:h:h')..'/manuals/'
" global dictionaries used with the plugin
source <sfile>:p:h:h/autoload/lsdyna_config_options.vim
source <sfile>:p:h:h/autoload/lsdyna_config_headers.vim
" turn on include path auto split function
if !exists("g:lsdynaInclPathAutoSplit")
  let g:lsdynaInclPathAutoSplit = 1
endif
" string used for comment
let g:lsdynaCommentString = '$-->'

"-------------------------------------------------------------------------------
"    COLORS
"-------------------------------------------------------------------------------

syntax on
colorscheme lsdyna
highlight QuickFixLine guifg=NONE guibg=NONE

"-------------------------------------------------------------------------------
"    SETTINGS
"-------------------------------------------------------------------------------

setlocal nocompatible
setlocal incsearch
setlocal hlsearch
setlocal ignorecase
setlocal smartcase
setlocal hidden
setlocal expandtab
setlocal tabstop=10
setlocal shiftwidth=10
setlocal virtualedit=all
setlocal noautochdir
setlocal noautoindent
setlocal shellslash
setlocal cursorline
setlocal backspace=2
setlocal wildmode=list,full
setlocal textwidth=100
setlocal listchars=tab:>-,trail:-
setlocal statusline=%F%m%r%h%w%=\ [%02n][%{&ff}\/%Y][%06l\/%06L,\%02v][%03p%%]
setlocal laststatus=2
setlocal list
setlocal completeopt=menuone,noinsert
setlocal previewheight=20
setlocal omnifunc=lsdyna_complete#Omnifunc
setlocal completefunc=lsdyna_complete#Completefunc
setlocal winaltkeys=no

"-------------------------------------------------------------------------------
"    FOLDING
"-------------------------------------------------------------------------------

setlocal foldexpr=getline(v:lnum)[0]!~'[*$]'
setlocal foldminlines=4
setlocal foldmethod=expr

"-------------------------------------------------------------------------------
"    AUTOGROUP
"-------------------------------------------------------------------------------

augroup lsdyna
  autocmd!
  autocmd VimEnter * cd %:p:h
  autocmd BufWrite * set fileformat=unix
  autocmd BufEnter * if empty(&filetype) | set filetype=lsdyna | endif
  autocmd CompleteDonePre * call lsdyna_complete#CompleteDone()
  " save current command line
  autocmd CmdlineLeave * let g:lsdyna_command_line = getcmdline()
augroup END

augroup lsdyna-lsManager
  autocmd!
  " set Qf window look
  autocmd BufReadPost quickfix setlocal modifiable | silent call LsDyna_qf_setLayout() | setlocal nomodifiable
  " focus view on quickfix item everytime a cursor is moved
  autocmd FileType qf autocmd CursorMoved <buffer> call lsdyna_manager#QfSetCursor()
augroup END

function LsDyna_qf_setLayout()
  let qf_context = getqflist({'context':''}).context
  if !empty(qf_context) && qf_context->has_key('quickfixbufferfunc')
    call call(qf_context.quickfixbufferfunc, [])
  endif
endfunction

"-------------------------------------------------------------------------------
"    MAPPINGS
"-------------------------------------------------------------------------------
nnoremap <A-f> :call lsdyna_quickpeek#PeekField()<CR>
" change 4 -> '$' sign at the line beginning
inoreabbrev 4 <C-R>=(col('.')==1 ? '$' : 4)<CR>
" comment/uncomment line
noremap <silent><buffer> <localleader>c :call lsdyna_misc#CommentLine()<CR>j
noremap <silent><buffer> <A-c> :call lsdyna_misc#CommentLine()<CR>j
"noremap <silent><buffer> <c-c> :call lsdyna_misc#CommentLine()<CR>j
" put empty comment line
"nnoremap <silent><buffer> <LocalLeader>c o$<ESC>0
nnoremap <silent><buffer> <LocalLeader>1 o$<ESC>0
" put separator line
nnoremap <silent><buffer> <LocalLeader>2 o$-------------------------------------------------------------------------------<ESC>0
nnoremap <silent><buffer> <LocalLeader>3 o$-------10--------20--------30--------40--------50--------60--------70--------80<ESC>0
" put title separator line below
nnoremap <silent><buffer> <LocalLeader>0 o$<ESC>79a-<ESC>yypO$<ESC>A    
" put title separator line above
nnoremap <silent><buffer> <LocalLeader>) O$<ESC>79a-<ESC>yypO$<ESC>A    
" jump to next keyword
nnoremap <silent><buffer> [[ ?^\*\a<CR>:nohlsearch<CR>zz
" jump to previous keyword
nnoremap <silent><buffer> ]] /^\*\a<CR>:nohlsearch<CR>zz
" check includes before write
cnoremap <expr><silent> <CR> 
 \ getcmdtype() == ':' &&
 \ getcmdline() !~? '!' &&
 \ (getcmdline() ==# 'wq' \|\| 'write' =~? '^'..split(getcmdline())[0])
 \ ?
 \ '<C-u>call lsdyna_include#ExCmd("'..escape(getcmdline(),'\')..'")<CR>'
 \ :
 \ '<C-]><CR>'
" autoformat function
noremap <buffer><script><silent> = :call lsdyna_autoformat#Autoformat()<CR>
noremap <buffer><script><silent> <A-e> :call lsdyna_autoformat#Autoformat()<CR>
" begining and end lines
inoreabbrev bof $-------------------------------------BOF---------------------------------------
inoreabbrev eof $-------------------------------------EOF---------------------------------------
" maping to open include files
noremap <buffer><silent> g<C-v> :call lsdyna_include#Open(line('.'),'v')<CR>
noremap <buffer><silent> gf :call lsdyna_include#Open(line('.'),'b')<CR>
noremap <buffer><silent> gF :call lsdyna_include#Open(line('.'),'s')<CR>
noremap <buffer><silent> gt :call lsdyna_include#Open(line('.'),'t')<CR>
noremap <buffer><silent> gT :call lsdyna_include#Open(line('.'),'T')<CR>
noremap <buffer><silent> gd :call lsdyna_include#Open(line('.'),'d')<CR>
noremap <buffer><silent> gD :call lsdyna_include#Open(line('.'),'D')<CR>
noremap <buffer><silent> g<C-d> :call lsdyna_include#Open(line('.'),'e')<CR>
noremap <buffer><silent> gy :cclose<CR>:call lsdyna_include#Open(line('.'),'y')<CR>
noremap <buffer><silent> gp :cclose<CR>:call lsdyna_include#Open(line('.'),'p')<CR>
" keyword text objects
vnoremap <buffer><silent> ak :call lsdyna_misc#KeywordTextObject()<CR>
onoremap <buffer><silent> ak :call lsdyna_misc#KeywordTextObject()<CR>
" ls-dyna manuall
noremap <buffer><silent> <F1> :call lsdyna_manual#Manual(line('.'))<CR>
" layout
noremap <buffer><silent> <F11> :LsKwordLayout peek<CR>
noremap <buffer><silent> <S-F11> :LsKwordLayout print<CR>
" LsKwordManager mappings (F12)
noremap <buffer><silent> <F12>* :LsKwordManager *<CR>
noremap <buffer><silent> <F12>. :call lsdyna_manager#QfOpen(g:lsdyna_qfid_last, 0)<CR>
noremap <buffer><silent> <F12><C-s> :LsKwordManager sensor<CR>
noremap <buffer><silent> <F12><F12> :LsKwordManager include<CR>
noremap <buffer><silent> <F12>C :LsKwordManager constrained<CR>
noremap <buffer><silent> <F12>I :call lsdyna_manager#QfOpen(g:lsdyna_qfid_lastIncl, 0)<CR>
noremap <buffer><silent> <F12>P :LsKwordManager parameter<CR>
noremap <buffer><silent> <F12>S :LsKwordManager set<CR>
noremap <buffer><silent> <F12>a :LsKwordManager airbag<CR>
noremap <buffer><silent> <F12>b :LsKwordManager boundary<CR>
noremap <buffer><silent> <F12>c :LsKwordManager contact<CR>
noremap <buffer><silent> <F12><C-c> :LsKwordManager control<CR>
noremap <buffer><silent> <F12>db :LsKwordManager database_history<CR>
noremap <buffer><silent> <F12>dC :LsKwordManager define_coordinate<CR>
noremap <buffer><silent> <F12>dc :LsKwordManager define_curve<CR>
noremap <buffer><silent> <F12>df :LsKwordManager define_friction<CR>
noremap <buffer><silent> <F12>dt :LsKwordManager define_transformation<CR>
noremap <buffer><silent> <F12>dv :LsKwordManager define_vector<CR>
noremap <buffer><silent> <F12>e :LsKwordManager element<CR>
noremap <buffer><silent> <F12>i :LsKwordManager include<CR>
noremap <buffer><silent> <F12>l :LsKwordManager load<CR>
noremap <buffer><silent> <F12>m :LsKwordManager mat<CR>
noremap <buffer><silent> <F12>n :LsKwordManager node\($\\|\s\)<CR>
noremap <buffer><silent> <F12>p :LsKwordManager part<CR>
noremap <buffer><silent> <F12>s :LsKwordManager section<CR>
noremap <buffer><silent> <F12>x :LsKwordManager database_cross_section<CR>
noremap <buffer><silent><expr> <F12>/ ':LsKwordManager '.input('LsManager ').'<CR>'
" LsKwordManager mappings (S-F12)
noremap <buffer><silent> <S-F12>* :LsKwordManager! *<CR>
noremap <buffer><silent> <S-F12><F12> :LsKwordManager! include<CR>
noremap <buffer><silent> <S-F12><S-F12> :LsKwordManager! include<CR>
noremap <buffer><silent> <S-F12>C :LsKwordManager! constrained<CR>
noremap <buffer><silent> <S-F12>P :LsKwordManager! parameter<CR>
noremap <buffer><silent> <S-F12>S :LsKwordManager! set<CR>
noremap <buffer><silent> <S-F12>a :LsKwordManager! airbag<CR>
noremap <buffer><silent> <S-F12>b :LsKwordManager! boundary<CR>
noremap <buffer><silent> <S-F12>c :LsKwordManager! contact<CR>
noremap <buffer><silent> <F12><C-c> :LsKwordManager! control<CR>
noremap <buffer><silent> <S-F12>db :LsKwordManager! database_history<CR>
noremap <buffer><silent> <S-F12>dC :LsKwordManager! define_coordinate<CR>
noremap <buffer><silent> <S-F12>dc :LsKwordManager! define_curve<CR>
noremap <buffer><silent> <S-F12>df :LsKwordManager! define_friction<CR>
noremap <buffer><silent> <S-F12>dt :LsKwordManager! define_transformation<CR>
noremap <buffer><silent> <S-F12>dv :LsKwordManager! define_vector<CR>
noremap <buffer><silent> <S-F12>e :LsKwordManager! element<CR>
noremap <buffer><silent> <S-F12>i :LsKwordManager! include<CR>
noremap <buffer><silent> <S-F12>l :LsKwordManager! load<CR>
noremap <buffer><silent> <S-F12>m :LsKwordManager! mat<CR>
noremap <buffer><silent> <S-F12>n :LsKwordManager! node<CR>
noremap <buffer><silent> <S-F12>p :LsKwordManager! part<CR>
noremap <buffer><silent> <S-F12>s :LsKwordManager! section<CR>
noremap <buffer><silent> <S-F12>x :LsKwordManager! database_cross_section<CR>
noremap <buffer><silent><expr> <S-F12>/ ':LsKwordManager! '.input('LsManager ').'<CR>'
 
"nnoremap <buffer><silent> <a-q> :call lsdyna_quickpeek#Quickpeek('', {'includes':0})<CR>
"noremap <buffer><silent><expr> <a-q> ':call lsdyna_quickpeek#Quickpeek("", {"mode":"'..mode()..'"})<CR>'
noremap <buffer><silent><expr> <a-q> ':<c-u>call lsdyna_quickpeek#Quickpeek("", {"mode":"'..mode()..'"})<CR>'
nnoremap <buffer><silent> <LocalLeader>q :call lsdyna_quickpeek#Quickpeek('', {'includes':0})<CR>
nnoremap <buffer><silent> <LocalLeader>Q :call lsdyna_quickpeek#Quickpeek('', {'includes':1})<CR>

nnoremap <buffer><silent> <LocalLeader>* :call lsdyna_misc#Asteriks()<CR>/<C-r>/<CR>

function! s:OpenPreProc()
  if &modified | write | endif
  let file = substitute(expand('%:p'), '/', '\', 'g')
  silent execute '!start /B' g:lsdynaPathPreProc file
endfunction
nnoremap <buffer><silent> <F8> :call <SID>OpenPreProc()<CR>

"-------------------------------------------------------------------------------
"    COMMANDS
"-------------------------------------------------------------------------------

"-------------------------------------------------------------------------------
" :LsKword

command! -buffer -range -nargs=+ LsKwordSet
 \ :call lsdyna_kword#Kword('set',<range>,<line1>,<line2>,<f-args>)
cnoreabbrev lks LsKwordSet

command! -buffer -range -nargs=* LsKwordFormat
 \ :call lsdyna_kword#Kword('format',<range>,<line1>,<line2>,<f-args>)
cnoreabbrev lkf LsKwordFormat

command! -buffer -range -nargs=* LsKwordEncrypt
 \ :call lsdyna_kword#Kword('encrypt',<range>,<line1>,<line2>,<f-args>)
cnoreabbrev lke LsKwordEncrypt

command! -buffer -nargs=1 -bang LsKwordManager
 \ :call lsdyna_manager#Manager(<bang>0, <f-args>)
cnoreabbrev lkm LsKwordManager
cnoreabbrev lkm! LsKwordManager!

command! -buffer -nargs=1 LsKwordLayout
 \ :call lsdyna_kword#Layout(<f-args>)
cnoreabbrev lkl LsKwordLayout

command! -buffer -range -nargs=+ LsKwordOffset
 \ :call lsdyna_offset#Offset(<range>,<line1>,<line2>,<f-args>)
cnoreabbrev lko LsKwordOffset

command! -buffer -nargs=1 LsKwordHelp
 \ :call lsdyna_manual#Manual(<f-args>)
cnoreabbrev lkh LsKwordHelp

"-------------------------------------------------------------------------------
" :LsNode

command! -buffer -range -nargs=+ LsNodeTranslate
 \ :call lsdyna_node#Node('translate',<range>,<line1>,<line2>,<f-args>)
cnoreabbrev lnt LsNodeTranslate

command! -buffer -range -nargs=+ LsNodeScale
 \ :call lsdyna_node#Node('scale',<range>,<line1>,<line2>,<f-args>)
cnoreabbrev lns LsNodeScale

command! -buffer -range -nargs=+ LsNodeMirror
 \ :call lsdyna_node#Node('mirror',<range>,<line1>,<line2>,<f-args>)
cnoreabbrev lnm LsNodeMirror

command! -buffer -range -nargs=+ -complete=file -bang LsNodeReplace {
   # w/ bang, replace nodes in all *NODE keywords
   if <bang>0
     execute 'LsKwordManager node\($\|\s\)'
     cclose
     g:lsdyna_cdo_count_max = len(getqflist())
     execute 'cdo LsNodeReplace ' .. <q-args>
   # w/o bang
   else
     lsdyna_node#Node('replace', <range>, <line1>, <line2>, <f-args>)
   endif
  }
cnoreabbrev lnr LsNodeReplace

"-------------------------------------------------------------------------------
" :LsElem

command! -buffer -range -nargs=* LsElemReverse
 \ :call lsdyna_element#Element('reverse',<range>,<line1>,<line2>,<f-args>)
cnoreabbrev ler LsElemReverse

command! -buffer -range -nargs=0 LsElemSort
 \ :call lsdyna_element#Element('sort',<range>,<line1>,<line2>,<f-args>)
cnoreabbrev les LsElemSort

"-------------------------------------------------------------------------------
" :LsCurve

command! -buffer -range -nargs=+ LsCurveOffset
 \ :call lsdyna_curve#Curve('offset',<range>,<line1>,<line2>,<bang>0,<f-args>)
cnoreabbrev lco LsCurveOffset

command! -buffer -range -nargs=+ LsCurveScale
 \ :call lsdyna_curve#Curve('scale',<range>,<line1>,<line2>,<bang>0,<f-args>)
cnoreabbrev lcs LsCurveScale

command! -buffer -range -nargs=* LsCurveCut
 \ :call lsdyna_curve#Curve('cut',<range>,<line1>,<line2>,<bang>0,<f-args>)
cnoreabbrev lcc LsCurveCut

command! -buffer -range -nargs=* LsCurveResample
 \ :call lsdyna_curve#Curve('resample',<range>,<line1>,<line2>,<bang>0,<f-args>)
cnoreabbrev lcr LsCurveResample

command! -buffer -range -nargs=* LsCurveAddpoint
 \ :call lsdyna_curve#Curve('add',<range>,<line1>,<line2>,<bang>0,<f-args>)
cnoreabbrev lca LsCurveAddpoint

command! -buffer -range -nargs=? -bang -complete=file LsCurveWrite
 \ :call lsdyna_curve#Curve('write',<range>,<line1>,<line2>,<bang>0,<f-args>)
cnoreabbrev lcw LsCurveWrite

command! -buffer -range -nargs=0 -bang LsCurvePlot
 \ :call lsdyna_curve#Curve('plot',<range>,<line1>,<line2>,<bang>0,<f-args>)
cnoreabbrev lcp LsCurvePlot

command! -buffer -range -nargs=+ -bang LsCurveFormat
 \ :call lsdyna_curve#Curve('format',<range>,<line1>,<line2>,<bang>0,<f-args>)
cnoreabbrev lcf LsCurveFormat

"-------------------------------------------------------------------------------
" :LsIncl

command! -buffer -nargs=? -bang LsInclComment
 \ :call lsdyna_include#CommentIncludes(<bang>0, <f-args>)
cnoreabbrev lic LsInclComment
cnoreabbrev lic! LsInclComment!

command! -buffer -nargs=1 -complete=file -bang LsInclCopy
 \ :call lsdyna_include#Copy(<bang>0, <f-args>)
cnoreabbrev liC LsInclCopy
cnoreabbrev liC! LsInclCopy!

"-------------------------------------------------------------------------------

"command! -buffer -range -nargs=* -complete=file LsEncryptFile
" \ :call lsdyna_encryption#EncryptFile(<f-args>)
"cnoreabbrev lef LsEncryptFile

command! -buffer -range -nargs=* -complete=file LsFileEncrypt
 \ :call lsdyna_encryption#EncryptFile(<f-args>)
cnoreabbrev lfe LsFileEncrypt

command -buffer -bang -nargs=? -complete=file LsFileSource
 \ :call lsdyna_source#SourceFile(<bang>0, <f-args>)
cnoreabbrev lfs LsFileSource

"-------------------------------------------------------------------------------

command! -buffer -nargs=0 LsKwordPeek
 \ :call lsdyna_quickpeek#PeekHeaderToggle()
cnoreabbrev lkp LsKwordPeek

command! -buffer -nargs=+ -range=% LsMakeMarkers
 \ :call lsdyna_misc#MakeMarkers(<line1>, <line2>, <f-args>)
cnoreabbrev lmm LsMakeMarkers

"command! -buffer -range -nargs=? -bang LsKwordDelete
" \ :call lsdyna_misc#KwordDelete(<bang>0, <range>, <line1>, <line2>, <f-args>)
"cnoreabbrev lkd LsKwordDelete
"cnoreabbrev lkd! LsKwordDelete!

"command! -buffer -range -nargs=? -bang LsKwordComment
" \ :call lsdyna_misc#KwordComment(<bang>0, <range>, <line1>, <line2>, <f-args>)
"cnoreabbrev lkc LsKwordComment
"cnoreabbrev lkc! LsKwordComment!

"-------------------------------------------------------------------------------
"    COMPLETION
"-------------------------------------------------------------------------------

" omni-completion
inoremap <Tab> <ESC>:<C-u>call lsdyna_complete#OmnifunctPre('')<CR>a<C-x><C-o>
nnoremap <Tab> :<C-u>call lsdyna_complete#OmnifunctPre('')<CR>:<C-u>call lsdyna_complete#extendLine()<CR>s<C-x><C-o>
inoremap <S-Tab> <ESC>:<C-u>call lsdyna_complete#OmnifunctPre('i')<CR>a<C-x><C-o>
nnoremap <S-Tab> :<C-u>call lsdyna_complete#OmnifunctPre('i')<CR>:<C-u>call lsdyna_complete#extendLine()<CR>s<C-x><C-o>

inoremap <C-Tab> <ESC>:<C-u>call lsdyna_complete#OmnifunctPre('i')<CR>a<C-x><C-o>
nnoremap <C-Tab> :<C-u>call lsdyna_complete#OmnifunctPre('i')<CR>:<C-u>call lsdyna_complete#extendLine()<CR>s<C-x><C-o>

" mappings below olways works in terminal
inoremap <C-x><c-o> <ESC>:<C-u>call lsdyna_complete#OmnifunctPre('')<CR>a<C-x><C-o>
"nnoremap <C-x><c-o> :<C-u>call lsdyna_complete#OmnifunctPre('')<CR>:<C-u>call lsdyna_complete#extendLine()<CR>s<C-x><C-o>
inoremap <C-x><C-q> <ESC>:<C-u>call lsdyna_complete#OmnifunctPre('i')<CR>a<C-x><C-o>
"nnoremap <C-x><C-q> :<C-u>call lsdyna_complete#OmnifunctPre('i')<CR>:<C-u>call lsdyna_complete#extendLine()<CR>s<C-x><C-o>

" user filename completion
"inoremap <C-x><c-f> <ESC>:<C-u>call lsdyna_complete#CompletefuncPre()<CR>A<C-x><C-u>
inoremap <expr> <C-x><C-f> getline('.')[0]=='$' ? '<C-x><C-f>' : '<ESC>:<C-u>call lsdyna_complete#CompletefuncPre()<CR>A<C-x><C-u>'

"-------------------------------------------------------------------------------

" restore vim functions
let &cpo = s:cpo_save

"-------------------------------------EOF---------------------------------------
