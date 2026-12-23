import React from 'react';
import VoiceLogo from './VoiceLogo';

// Same phrases the SpeechController understands (see HomeSections `commands`)
const commands = ['electronics', 'item three', 'add', 'check out'];

// Navy side panel of the sign-in and register cards
const AuthAside = ({ title, text }) => (
  <aside className='auth-aside'>
    <VoiceLogo />
    <h2>{title}</h2>
    <p>{text}</p>
    <div className='auth-aside-commands'>
      <span>Once you are in, try saying</span>
      <div>
        {commands.map((c) => <kbd key={c}>{c}</kbd>)}
      </div>
    </div>
  </aside>
);

export default AuthAside;
