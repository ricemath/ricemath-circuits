step "NuGet package: pack with the native library, replay from the package"
nice -n 10 cargo build --offline --locked --release -j 2 -p ricemath-circuits-capi
bash csharp/pack.sh
