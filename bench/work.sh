# what scripts do most: loops, arithmetic, expansion, functions, case
i=0 n=$1 t=
f() { case $1 in *7) t=${2%x*};; *) t=$2;; esac; }
while [ $i -lt $n ]; do i=$((i + 1)); f "$i" "a${i}x$((i * 3))"; set -- $t b c; done
echo "$t $#"
