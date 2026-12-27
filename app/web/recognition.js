// One dedicated worker per selection. Its lifetime also bounds WASM memory.
import * as ort from './pkg/ort.wasm.min.mjs';

ort.env.wasm.numThreads = 1;
ort.env.wasm.wasmPaths = new URL('./pkg/', import.meta.url).href;
let session;

self.onmessage = async ({ data }) => {
  try {
    if (data instanceof Uint8Array) {
      session = await ort.InferenceSession.create(data, {
        executionProviders: ['wasm'],
      });
      if (session.inputNames.length !== 1 || session.outputNames.length !== 1) {
        throw new Error('Expected one ONNX input and output');
      }
      self.postMessage(null);
      return;
    }

    const [values, shape] = data;
    const input = new ort.Tensor('float32', values, shape);
    const result = await session.run({ [session.inputNames[0]]: input });
    const output = result[session.outputNames[0]];
    // Same 32 MiB score limit as the native worker, before transferring to UI.
    if (output.type !== 'float32' || output.data.length > 8 * 1024 * 1024) {
      throw new Error('Invalid or oversized ONNX output');
    }
    self.postMessage([output.data, output.dims], [output.data.buffer]);
  } catch (error) {
    self.postMessage(String(error));
  }
};
