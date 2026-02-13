let src = $env.src?;

if $src != null {
    let pkg_out = $"($env.out)/node_modules/($env.pname)"

    mkdir $pkg_out

    (bsdtar
        --extract
        --file $src
        --directory $pkg_out
        --strip-components=1
        --no-same-owner
        --no-same-permissions)

    # echo $"node_modules/($env.pname)" | save $"($env.out)/self"
}
