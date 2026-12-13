test_dir="./tests/latex/testfiles";

if [[ $# -eq 0 ]]; then
    for config in luatex-1 luatex-2 pdftex-1 pdftex-2; do
        for path in $test_dir/*.lvt; do
            test="$(basename $path .lvt)";
            l3build save --config tests/latex/config-$config $test || exit 1;
        done
    done
else
    test="$(basename "$1" .lvt)";

    if [ -f $test_dir/$test.lvt ]; then
        for config in luatex-1 luatex-2 pdftex-1 pdftex-2; do
            l3build save --config tests/latex/config-$config $test || exit 1;
        done
    else
        echo "Test file $test.lvt not found in $test_dir";
        exit 1;
    fi
fi
