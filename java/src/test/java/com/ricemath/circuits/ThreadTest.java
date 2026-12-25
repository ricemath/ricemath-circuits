package com.ricemath.circuits;

import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;

/** Four threads call the library at the same time and get the same results as one thread. */
public final class ThreadTest {
    private ThreadTest() { }

    private static double[] work(int seed) {
        double[] out = new double[200];
        for (int i = 0; i < out.length; i++) {
            double r = 100.0 * (seed + 1) + i;
            out[i] = Circuits.rcCutoffHz(r, 1e-8);
            try {
                Circuits.rcCutoffHz(-r, 1e-8);
                throw new AssertionError("no exception");
            } catch (CircuitsException expected) {
                Check.that(expected.kind() == CircuitsException.Kind.INVALID, "kind");
            }
        }
        return out;
    }

    /**
     * Runs the test.
     *
     * @param args not used
     * @throws Exception when a thread fails
     */
    public static void main(String[] args) throws Exception {
        ExecutorService pool = Executors.newFixedThreadPool(4);
        try {
            List<Future<double[]>> futures = new ArrayList<>();
            for (int seed = 0; seed < 4; seed++) {
                int s = seed;
                futures.add(pool.submit(() -> work(s)));
            }
            for (int seed = 0; seed < 4; seed++) {
                Check.that(java.util.Arrays.equals(futures.get(seed).get(), work(seed)), "thread " + seed);
            }
        } finally {
            pool.shutdown();
        }
        System.out.println("ThreadTest ok");
    }
}
