function createSlotboundProgress(status, percentage, meter, steps, archiveSize, publish) {
  let currentStep = 0;
  let stopped = false;
  let archiveFinished = false;
  let received = 0;
  function enter(step, message) {
    if (stopped || step < currentStep) return;
    if (step !== currentStep) {
      steps[currentStep].removeAttribute('aria-current');
      steps[currentStep].dataset.complete = '';
      steps[step].setAttribute('aria-current', 'step');
      currentStep = step;
    }
    status.textContent = message;
    percentage.textContent = '';
    meter.removeAttribute('value');
    meter.removeAttribute('data-tiny');
    meter.setAttribute('aria-label', 'Startup activity');
  }
  return {
    startEngine() { enter(0, 'Starting the game engine…'); },
    checkPackage() {
      if (currentStep === 0) enter(1, 'Checking game files…');
    },
    selectPackage(cached) {
      enter(1, cached ? 'Reading cached game files…' : 'Waiting for game files…');
    },
    archiveProgress(xhr, event) {
      if (stopped || currentStep !== 1 || archiveFinished) return false;
      const bytes = event.loaded;
      if (!Number.isSafeInteger(bytes) || bytes <= received) return false;
      received = bytes;
      if (status.textContent !== 'Downloading game files…') status.textContent = 'Downloading game files…';
      const encoding = xhr.getResponseHeader('Content-Encoding');
      if (xhr.status !== 200 || (encoding && encoding.toLowerCase() !== 'identity')
        || (event.lengthComputable && event.total !== archiveSize)) return true;
      // A progress event is not proof that a complete response was received.
      if (bytes >= archiveSize) return true;
      publish(bytes);
      meter.setAttribute('aria-label', 'Game files downloaded');
      meter.max = archiveSize;
      meter.value = bytes;
      const ratio = Math.floor(100 * bytes / archiveSize);
      meter.toggleAttribute('data-tiny', ratio === 0);
      percentage.textContent = ratio ? `${ratio}%` : '<1%';
      return true;
    },
    archiveReceived(bytes) {
      if (stopped || bytes !== archiveSize) return false;
      if (archiveFinished) return true;
      archiveFinished = true;
      publish(bytes);
      enter(1, 'Preparing game files…');
      return true;
    },
    startMenu() { enter(2, 'Loading game assets…'); },
    openMenu() { enter(2, 'Opening the menu…'); },
    stop() { stopped = true; },
  };
}
