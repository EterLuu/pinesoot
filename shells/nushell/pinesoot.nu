# Pinesoot 松烟 · generated from palette.json, do not edit by hand
# 用法：在 config.nu 里加一行  source ~/.config/pinesoot/pinesoot.nu

$env.config.color_config = {
    separator: dark_gray
    leading_trailing_space_bg: { attr: n }
    header: yellow_bold
    empty: blue
    bool: cyan
    int: magenta
    float: magenta
    filesize: cyan
    duration: cyan
    datetime: blue
    range: default
    string: default
    nothing: dark_gray
    binary: magenta
    cell-path: default
    row_index: dark_gray
    record: default
    list: default
    closure: green
    hints: dark_gray
    search_result: { fg: black bg: yellow }
    shape_block: blue
    shape_bool: cyan
    shape_closure: green
    shape_custom: green
    shape_datetime: blue
    shape_directory: cyan
    shape_external: green
    shape_externalarg: default
    shape_external_resolved: green
    shape_filepath: cyan
    shape_flag: cyan
    shape_float: magenta
    shape_garbage: red_bold
    shape_globpattern: cyan
    shape_int: magenta
    shape_internalcall: green
    shape_keyword: yellow
    shape_list: blue
    shape_literal: blue
    shape_match_pattern: green
    shape_nothing: dark_gray
    shape_operator: cyan
    shape_pipe: blue
    shape_range: magenta
    shape_record: blue
    shape_redirection: blue
    shape_signature: green
    shape_string: yellow
    shape_string_interpolation: yellow
    shape_table: blue
    shape_variable: blue
    shape_vardecl: blue
}

# 没设 LS_COLORS 时，nushell 的 ls 会用自带的高饱和颜色
$env.LS_COLORS = (
    if ($env.LS_COLORS? | is-not-empty) {
        $env.LS_COLORS
    } else if (which dircolors | is-not-empty) {
        ^dircolors -b | lines | first | parse -r "LS_COLORS='(?<v>.*)';" | get v.0
    } else {
        'di=01;34:ln=01;36:ex=01;32:pi=33:so=01;35:bd=33;01:cd=33;01:*.zip=01;31:*.tar=01;31:*.gz=01;31:*.png=01;35:*.jpg=01;35'
    }
    | split row ':'
    | where { |it| ($it | is-not-empty) and not ($it =~ '^(ow|tw|st|su|sg|or|mi)=') }
    | append 'ow=01;34:tw=01;34;04:st=01;34;04:su=01;31:sg=01;33:or=01;31:mi=01;31'
    | str join ':'
)

# 你已有的 bat 颜色设置优先
let bat_config = ($env.BAT_CONFIG_PATH? | default ($env.XDG_CONFIG_HOME? | default '~/.config' | path join 'bat' 'config') | path expand)
if ($env.BAT_THEME? | is-empty) and not (($bat_config | path exists) and (open --raw $bat_config | str contains '--theme')) {
    $env.BAT_THEME = 'ansi'
}
