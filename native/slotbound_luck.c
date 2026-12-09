/* Reconstructed from the supplied x64 executable, RVAs 0x5250..0x5abf.
 * This development library implements the game ABI without the release loader.
 * Original C/C++ source and original identifiers were not available. */
#include <math.h>
#include <stddef.h>
#include <string.h>

#ifdef _WIN32
#define API __declspec(dllexport)
#else
#define API __attribute__((visibility("default")))
#endif

typedef struct {
    double missedWaves, currentWave;
    int currentWavePresent, currentWaveHadSpin, currentWaveWon, guaranteePending;
} SbPityState;

API unsigned int SbLuckAbi(unsigned int pitySize) { return pitySize == 32; }

API double SbLuckChance(double wave, double streak, int used, double earned,
                       double maxPermanent, const double *chances, unsigned int count) {
    unsigned int cap, index;
    double result;
    if (!isfinite(wave) || !isfinite(streak) || !isfinite(earned) ||
        !isfinite(maxPermanent) || !chances || count != 6) return -1;
    if ((wave != 2 && wave != 3) || used || earned > maxPermanent) return -2;
    cap = wave == 2 ? 5 : 6;
    if (streak >= cap) index = cap - 1;
    else {
        if (streak < 1 || floor(streak) != streak) return 0;
        index = (unsigned int)streak - 1;
    }
    result = chances[index];
    if (!isfinite(result) || result < 0 || result > 1) return -1;
    return result;
}

static double odds(double value, double total) {
    double p;
    if (total <= 0) return 0;
    p = value / total;
    return p > 0 && p < 1 ? p / (1 - p) : 0;
}

API unsigned int SbLuckChoose(const double *weights, unsigned int weightCount,
                             const double *candidateWeights, unsigned int count, double roll) {
    double total = 0, sum = 0, point;
    unsigned int i;
    if (!weights || !candidateWeights || weightCount != 6 || !count || count > 4096 ||
        !isfinite(roll) || roll < 0 || roll > 1) return 0;
    for (i = 0; i < 6; ++i) {
        if (!isfinite(weights[i]) || weights[i] < 0) return 0;
        total += weights[i];
    }
    if (!isfinite(total)) return 0;
    for (i = 0; i < count; ++i) {
        if (!isfinite(candidateWeights[i]) || candidateWeights[i] < 0) return 0;
        sum += odds(candidateWeights[i], total);
    }
    if (!isfinite(sum)) return 0;
    if (sum <= 0) return (unsigned int)floor(count * roll) + 1;
    point = sum * roll;
    for (i = 0; i < count; ++i) {
        double w = odds(candidateWeights[i], total);
        if (w > point) return i + 1;
        point -= w;
    }
    return count;
}

API void SbPityReset(SbPityState *s) { if (s) memset(s, 0, sizeof(*s)); }

API int SbPityImport(SbPityState *s, double missed, int pending, double current,
                    int present, int hadSpin, int won) {
    if (!s || !isfinite(missed) || !isfinite(current)) return -1;
    s->missedWaves = missed < 0 ? 0 : missed > 3 ? 3 : floor(missed);
    s->currentWave = current;
    s->currentWavePresent = present != 0;
    s->currentWaveHadSpin = hadSpin != 0;
    s->currentWaveWon = won != 0;
    s->guaranteePending = pending != 0;
    return 1;
}

API int SbPityNote(SbPityState *s, double wave, int won, int excluded) {
    double w;
    if (!s || !isfinite(wave)) return -1;
    w = floor(wave);
    if (w < 4 || excluded) return 0;
    s->currentWave = w;
    s->currentWavePresent = s->currentWaveHadSpin = 1;
    if (won) {
        s->currentWaveWon = 1;
        s->guaranteePending = 0;
        s->missedWaves = 0;
    }
    return 1;
}

API int SbPityFinish(SbPityState *s, double wave) {
    double w;
    if (!s || !isfinite(wave) || !isfinite(s->missedWaves)) return -1;
    w = floor(wave);
    if (w < 4) {
        s->currentWave = 0;
        s->currentWavePresent = s->currentWaveHadSpin = s->currentWaveWon = 0;
        return 0;
    }
    if (s->currentWavePresent && s->currentWave == w && s->currentWaveHadSpin) {
        if (s->currentWaveWon) {
            s->missedWaves = 0;
            s->guaranteePending = 0;
        } else {
            s->missedWaves = fmin(3, fmax(0, s->missedWaves) + 1);
            if (s->missedWaves >= 3) s->guaranteePending = 1;
        }
    }
    s->currentWave = 0;
    s->currentWavePresent = s->currentWaveHadSpin = s->currentWaveWon = 0;
    return s->guaranteePending != 0;
}

API int SbPityEligible(const SbPityState *s, double wave, int excluded, int alreadyForced) {
    if (!s || !isfinite(wave)) return -1;
    return floor(wave) >= 4 && s->guaranteePending && !excluded && !alreadyForced;
}

API int SbPityForce(SbPityState *s, double futureSpins, double roll) {
    if (!s || !isfinite(futureSpins) || !isfinite(roll) || roll < 0 || roll > 1) return -1;
    if (!s->guaranteePending) return 0;
    if (futureSpins < 0 || floor(futureSpins) <= 0 || 1 / (floor(futureSpins) + 1) > roll) {
        s->guaranteePending = 0;
        return 1;
    }
    return 0;
}
