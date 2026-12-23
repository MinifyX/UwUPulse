import { loadNyuPoses, NYU_APP_POSES } from '@uwusuite/design';
import React from 'react';
import ReactDOM from 'react-dom/client';
import { App } from './App';
import { prepareDocument } from './lib/appearance';
import './styles/index.css';

// /boot.js put theme, contrast and motion on <html> already; the font and the
// language follow before the first render.
prepareDocument();

// Nyu's painted poses come with the release build (private repository, never
// in this one); without them there is simply no Nyu.
void loadNyuPoses(`${import.meta.env.BASE_URL}nyu/`, { app: NYU_APP_POSES.UwUPulse });

const root = document.getElementById('root');
if (!root) throw new Error('#root missing from index.html');

ReactDOM.createRoot(root).render(
  <React.StrictMode>
    <App />
  </React.StrictMode>,
);
