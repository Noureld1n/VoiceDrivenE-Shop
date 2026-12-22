import React from 'react';

// CSS-only brand mark: a headphone that vibrates while sound waves pulse out of both ear cups
const VoiceLogo = () => (
  <span className='voice-logo' aria-hidden='true'>
    <span className='voice-logo-wave voice-logo-wave-left' />
    <span className='voice-logo-wave voice-logo-wave-left voice-logo-wave-late' />
    <span className='voice-logo-set'>
      <span className='voice-logo-band' />
      <span className='voice-logo-cup voice-logo-cup-left' />
      <span className='voice-logo-cup voice-logo-cup-right' />
      <span className='voice-logo-bars'><i /><i /><i /></span>
    </span>
    <span className='voice-logo-wave voice-logo-wave-right' />
    <span className='voice-logo-wave voice-logo-wave-right voice-logo-wave-late' />
  </span>
);

export default VoiceLogo;
