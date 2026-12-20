// Put into the page before the game starts (plan_delay.json): keeps a copy of all sound that goes to the speakers.
(() => {
  const connect = AudioNode.prototype.connect;
  let rate = 0;
  const pieces = [];
  const taps = new Map();
  AudioNode.prototype.connect = function (to, ...rest) {
    if (to instanceof AudioDestinationNode) {
      const c = this.context;
      if (c instanceof AudioContext) {
        if (!taps.has(c)) {
          rate = c.sampleRate;
          const code = "registerProcessor('om-tap', class extends AudioWorkletProcessor { constructor() { super(); this.b = []; } "
            + "process(i) { const a = i[0][0]; this.b.push(a ? a.slice() : new Float32Array(128)); "
            + "if (this.b.length >= 64) { this.port.postMessage(this.b); this.b = []; } return true; } });";
          taps.set(c, c.audioWorklet.addModule(URL.createObjectURL(new Blob([code], { type: "text/javascript" }))).then(() => {
            const n = new AudioWorkletNode(c, "om-tap", { numberOfOutputs: 1 });
            n.port.onmessage = (e) => pieces.push(...e.data);
            connect.call(n, c.destination); // silent, but keeps it running
            return n;
          }));
        }
        taps.get(c).then((n) => connect.call(this, n));
      }
    }
    return connect.call(this, to, ...rest);
  };
  window.om_recorded = () => pieces.length * 128 / rate + " s at " + rate;
  window.om_wav = () => {
    const n = pieces.length * 128, b = new Uint8Array(44 + n * 2), v = new DataView(b.buffer);
    const text = (at, s) => [...s].forEach((c, i) => v.setUint8(at + i, c.charCodeAt(0)));
    text(0, "RIFF"); v.setUint32(4, 36 + n * 2, true); text(8, "WAVEfmt "); v.setUint32(16, 16, true); v.setUint16(20, 1, true);
    v.setUint16(22, 1, true); v.setUint32(24, rate, true); v.setUint32(28, rate * 2, true); v.setUint16(32, 2, true); v.setUint16(34, 16, true);
    text(36, "data"); v.setUint32(40, n * 2, true);
    pieces.forEach((p, k) => p.forEach((x, i) => v.setInt16(44 + (k * 128 + i) * 2, Math.max(-1, Math.min(1, x)) * 32767, true)));
    let s = "";
    for (let i = 0; i < b.length; i += 32768) s += String.fromCharCode(...b.subarray(i, i + 32768));
    return btoa(s);
  };
})();
