let deps = $env.nodeInputs? | default "";

if $deps != "" {
    $deps | split row " " | split column ":" | rename pname path | each { |dep|
        mkdir $"($env.out)/node_modules/($dep.pname | path dirname)"
        ln -s $"($dep.path)/node_modules/($dep.pname)" $"($env.out)/node_modules/($dep.pname)"
    }
}
