import React from 'react';
import { AiOutlineAudio, AiOutlineHeart, AiOutlineCar, AiOutlineSafety } from 'react-icons/ai';

const highlights = [
  { icon: <AiOutlineAudio />, title: 'Hands-free shopping', text: 'Browse, add to cart and check out by voice' },
  { icon: <AiOutlineHeart />, title: 'Save favourites', text: 'Keep products in your wishlist for later' },
  { icon: <AiOutlineCar />, title: 'Track your orders', text: 'Follow every order from checkout to delivery' },
  { icon: <AiOutlineSafety />, title: 'Secure accounts', text: 'Protected sign-in and private order history' },
];

// Commands match what SpeechController actually understands (see README "Voice Commands")
const steps = [
  { title: 'Allow the microphone', text: 'Click allow when your browser asks. The red mic button shows it is listening.' },
  { title: 'Say what you want', text: 'Pick a category or open a product by its number on the card.' },
  { title: 'Add and check out', text: 'Add items, open the cart and place the order, all without a click.' },
];
const commands = ['electronics', 'item three', 'add', 'shopping', 'check out', 'like two', 'orders', 'scroll down'];

export const HighlightsStrip = () => (
  <div className="home-highlights">
    {highlights.map((h) => (
      <div key={h.title} className="home-highlight">
        <div className="home-highlight-icon">{h.icon}</div>
        <div>
          <h4>{h.title}</h4>
          <p>{h.text}</p>
        </div>
      </div>
    ))}
  </div>
);

export const VoiceHowTo = () => (
  <section className="voice-howto" id="voice-guide">
    <div className="categories-header">
      <h2>How voice shopping works</h2>
      <p>Three steps, no hands needed</p>
    </div>
    <div className="voice-steps">
      {steps.map((s, i) => (
        <div key={s.title} className="voice-step">
          <span className="voice-step-number">{i + 1}</span>
          <h3>{s.title}</h3>
          <p>{s.text}</p>
        </div>
      ))}
    </div>
    <div className="voice-commands">
      <p>Try saying</p>
      {commands.map((c) => <span key={c} className="category-voice-hint">"{c}"</span>)}
    </div>
  </section>
);
