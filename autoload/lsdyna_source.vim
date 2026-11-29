"-------------------------------------BOF---------------------------------------
"
" Vim filetype plugin file
"
" Language:     VIM Script
" Filetype:     LS-Dyna FE solver input file
" Maintainer:   Bartosz Gradzik <bartosz.gradzik@hotmail.com>
" Last Change:  08.12.2025
"
"-------------------------------------------------------------------------------

def s:NestedSplit(strin: string): list<string>

    var str_split = []
    var str_current = ''
    var depth = 0
    var in_single = v:false
    var in_double = v:false

    for i in range(len(strin))
        var char = strin[i]

        # quotes
        if char == "'" && !in_double
            in_single = !in_single
            str_current ..= char
            continue
        elseif char == '"' && !in_single
            in_double = !in_double
            str_current ..= char
            continue
        endif

        # parenthesis depth
        if !in_single && !in_double
            if char == '('
                depth += 1
            elseif char == ')'
                 depth -= 1
            endif
        endif

        # build partial string
        if char == ',' && depth == 0 && !in_single && !in_double
            add(str_split, str_current)
            str_current = ''
        else
            str_current ..= char
        endif

    endfor

    # add last piece
    add(str_split, str_current)

    return str_split

enddef

"-------------------------------------------------------------------------------

"command -buffer -bang -nargs=? -complete=file LsFileSource
" \ :call FileSource(<bang>0, <f-args>)	
"cnoreabbrev lfs LsFileSource

function lsdyna_source#SourceFile(bang, ...)

    " save copy of file
    if a:0 == 0
        let fname = fnamemodify(expand('%'), ':t:r') .. '_SOURCED.' .. fnamemodify(expand('%'), ':e')
    else
        let fname = a:1
    endif
    " using ! in command overwrite existing file
    if !a:bang
        try
            silent execute 'saveas' fname
        catch /^E13/
            return
        endtry
    elseif a:bang
        silent execute 'saveas!' fname
    endif

    " find all source lines
    execute 'vimgrep />>/j %'

    for qf in getqflist()

        " This looks like unnecessary since line content is already stored
        " in 'text' member after vimgrep execution. But it is possible to
        " execute substitute command to change line content after vimgrep
        " execution. I want to use new line so I overwrite vimgreo content
        " here.
        let qf.text = getline(qf.lnum)

        " ignore command line
        if qf.text[0] == '$'
            continue
        endif

        " extract line marker & optional output format and clean line
        let marker = matchstr(qf.text, '\c>>\S*\(\s\|$\)')     " >>node
        let out_fmt = trim(marker[2:])                         "   node, case w/o output format empty string is return
        let line = trim(substitute(qf.text, marker, '', ''))   " >>node, removed from line

        "-----------------------------------------------------------------------
        " do stuff w/o output format
        if empty(out_fmt)

            call cursor(qf.lnum, 0)
            execute line

        "-----------------------------------------------------------------------
        " do stuff with output formats
        else

            " split line into arguments, separator sign is comma
            " since comma can be used inside ls-dyna functions I must use only
            " unnessted commas in line. Function to do it is slow so I am using
            " it only for lines with ( ' " characters. For other cases I assume
            " there is no nested commas and use vim standard split() function.

            " nested case -> slow
            if stridx(line, '(') > -1 || stridx(line, '''') > -1 || stridx(line, '"') > -1
                let args = <sid>NestedSplit(line)
            " unnetsed case -> quick
            else
                let args = split(line, ',', v:true)
            endif

            " before I can use arguments I need prepare them
            for i in range(len(args))
                let args[i] = trim(args[i])
                " handle parameter lines as string
                if empty(args[i])
                    let args[i] = '""'
                endif
                " insert empty string for empty arguments
                if args[i][0] == '&' || args[i][0] == '<'
                    let args[i] = "'" .. args[i] .. "'"
                endif
            endfor

            " get output format alias from variable if used
            if out_fmt[0] !~ '[%,]'
                if !has_key(l:, out_fmt)
                    echo 'Error! Format alias ' .. out_fmt .. ' not found.'
                    return
                else
                    let out_fmt = l:[out_fmt]
                endif
            endif

            "-------------------------------------------------------------------
            " free format
            if out_fmt == ','

                let out_fmt  = ' ' .. repeat('%s, ', len(args))[:-3]

            "-------------------------------------------------------------------
            " fixed format
            else
                " update format output, trim or extend depend on number of args
                let len_args = len(args)
                let len_ofmt = split(out_fmt, '%')->len()
                if len_args > len_ofmt " extend output format
                    let l_fmt = split(out_fmt, '%')
                    let out_fmt  = out_fmt .. repeat('%'..l_fmt[-1], len_args-len_ofmt)
                elseif len_args < len_ofmt " cut output format
                    let l_fmt = split(out_fmt, '%')
                    let out_fmt = '%' .. l_fmt[0 : len_args-1]->join('%')
                endif

            endif

            " build final printf() function for sourced line output
            let cmd  = 'echon printf("' .. out_fmt .. '",' .. join(args, ',') .. ')'
            "echo cmd
            call execute(cmd)->setline(qf.lnum)

        endif

    endfor

    write
    echo 'Msg: Sourced ' .. len(getqflist()) .. ' lines.'

endfunction

"-------------------------------------------------------------------------------
