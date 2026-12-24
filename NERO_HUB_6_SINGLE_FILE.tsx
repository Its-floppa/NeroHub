// src/AppCombined.tsx
// Single‑file implementation of NERO HUB 6.0
// All components, data, styles and the main App are in one file.

import React, { useState } from 'react';

/* --------------------------------------------------------------
   1.  DATA
   --------------------------------------------------------------*/
const featureData: Record<string, { name: string; features: string[] }> = {
  'AUTO PLAY': {
    name: 'AUTO PLAY',
    features: [
      'Auto Dunk',
      'Dunk Height',
      'Height',
      'Jump Shot Height',
      'Shot Height',
      'Anti Push',
      'Walk Through Players',
      'Infinite Stamina',
      'Sprint Without Draining',
      'Sprint For Dunks',
      'Auto Takeover',
      'No Cold Zone',
      'No Debounce',
      'Share Build',
    ],
  },
  'BADGE FARM': {
    name: 'BADGE FARM',
    features: [
      'Mascot',
      'Add Mascot',
      'Add',
      'Custom Mascot',
      'Wear Mascot',
      'Logo',
      'Custom Logo',
      'Remove Post Effects',
      'Fullbright',
      'Custom FOV',
      'Field of View',
      'Spectate',
      'Spectate Player',
    ],
  },
  REC: {
    name: 'REC',
    features: ['Custom Name', 'Name', 'Build Name', 'Green Celebration', 'Celebration', 'Delay', 'Preview'],
  },
  'PERFECT TIMING': {
    name: 'PERFECT TIMING',
    features: [
      'Custom Shot Meter',
      'Appearance',
      'Visual Customization',
      'Display',
      'Style',
      'Color',
      'Gradient',
    ],
  },
  'AUTO SHOOT': {
    name: 'AUTO SHOOT',
    features: ['Custom Shot Meter', 'Appearance', 'Visual Customization', 'Display', 'Style', 'Color', 'Gradient'],
  },
  DRIBBLE: {
    name: 'DRIBBLE',
    features: ['Custom Shot Meter', 'Appearance', 'Visual Customization', 'Display', 'Style', 'Color', 'Gradient'],
  },
  'DRIBBLE COMBOS': {
    name: 'DRIBBLE COMBOS',
    features: [
      'Custom Shot Meter',
      'Appearance',
      'Visual Customization',
      'Display',
      'Style',
      'Color',
      'Gradient',
    ],
  },
  'COMBO CREATOR': {
    name: 'COMBO CREATOR',
    features: [
      'Custom Shot Meter',
      'Appearance',
      'Visual Customization',
      'Display',
      'Style',
      'Color',
      'Gradient',
    ],
  },
  'MOVE RECORDER': {
    name: 'MOVE RECORDER',
    features: [
      'Custom Shot Meter',
      'Appearance',
      'Visual Customization',
      'Display',
      'Style',
      'Color',
      'Gradient',
    ],
  },
  'BLOCK AND REBOUND': {
    name: 'BLOCK AND REBOUND',
    features: [
      'Custom Shot Meter',
      'Appearance',
      'Visual Customization',
      'Display',
      'Style',
      'Color',
      'Gradient',
    ],
  },
  'AUTO GUARD': {
    name: 'AUTO GUARD',
    features: [
      'Custom Shot Meter',
      'Appearance',
      'Visual Customization',
      'Display',
      'Style',
      'Color',
      'Gradient',
    ],
  },
  'PRACTICE DEFENDER': {
    name: 'PRACTICE DEFENDER',
    features: [
      'Custom Shot Meter',
      'Appearance',
      'Visual Customization',
      'Display',
      'Style',
      'Color',
      'Gradient',
    ],
  },
  SPOTS: {
    name: 'SPOTS',
    features: [
      'Custom Shot Meter',
      'Appearance',
      'Visual Customization',
      'Display',
      'Style',
      'Color',
      'Gradient',
    ],
  },
  'PASS LINK': {
    name: 'PASS LINK',
    features: [
      'Custom Shot Meter',
      'Appearance',
      'Visual Customization',
      'Display',
      'Style',
      'Color',
      'Gradient',
    ],
  },
  PLAYER: {
    name: 'PLAYER',
    features: [
      'Custom Shot Meter',
      'Appearance',
      'Visual Customization',
      'Display',
      'Style',
      'Color',
      'Gradient',
    ],
  },
  WORLD: {
    name: 'WORLD',
    features: [
      'Custom Shot Meter',
      'Appearance',
      'Visual Customization',
      'Display',
      'Style',
      'Color',
      'Gradient',
    ],
  },
  'IDENTITY AND CELEBRATIONS': {
    name: 'IDENTITY AND CELEBRATIONS',
    features: [
      'Custom Shot Meter',
      'Appearance',
      'Visual Customization',
      'Display',
      'Style',
      'Color',
      'Gradient',
    ],
  },
  'CUSTOM GREEN EFFECTS': {
    name: 'CUSTOM GREEN EFFECTS',
    features: [
      'Custom Shot Meter',
      'Appearance',
      'Visual Customization',
      'Display',
      'Style',
      'Color',
      'Gradient',
    ],
  },
  'CUSTOM METER': {
    name: 'CUSTOM METER',
    features: [
      'Custom Shot Meter',
      'Appearance',
      'Visual Customization',
      'Display',
      'Style',
      'Color',
      'Gradient',
    ],
  },
  'HOME AND INFO': {
    name: 'HOME AND INFO',
    features: ['Changelog', 'Credits', 'Updates'],
  },
  SETTINGS: {
    name: 'SETTINGS',
    features: [
      'Menu Key',
      'UI Scale',
      'Theme',
      'Accent Color',
      'Notifications',
      'Save Configuration',
      'Load Configuration',
      'Reset Configuration',
    ],
  },
};

/* --------------------------------------------------------------
   2.  COMPONENTS
   --------------------------------------------------------------*/
const AutoPlay = () => {
  const features = featureData['AUTO PLAY'].features;
  return (
    <section className="category-section">
      <h2>{featureData['AUTO PLAY'].name}</h2>
      <ul className="feature-list">
        {features.map((f, i) => (
          <li key={i} className="feature-item">
            {f}
          </li>
        ))}
      </ul>
    </section>
  );
};

const BadgeFarm = () => {
  const features = featureData['BADGE FARM'].features;
  return (
    <section className="category-section">
      <h2>{featureData['BADGE FARM'].name}</h2>
      <ul className="feature-list">
        {features.map((f, i) => (
          <li key={i} className="feature-item">
            {f}
          </li>
        ))}
      </ul>
    </section>
  );
};

const Rec = () => {
  const features = featureData['REC'].features;
  return (
    <section className="category-section">
      <h2>{featureData['REC'].name}</h2>
      <ul className="feature-list">
        {features.map((f, i) => (
          <li key={i} className="feature-item">
            {f}
          </li>
        ))}
      </ul>
    </section>
  );
};

const PerfectTiming = () => {
  const features = featureData['PERFECT TIMING'].features;
  return (
    <section className="category-section">
      <h2>{featureData['PERFECT TIMING'].name}</h2>
      <ul className="feature-list">
        {features.map((f, i) => (
          <li key={i} className="feature-item">
            {f}
          </li>
        ))}
      </ul>
    </section>
  );
};

const AutoShoot = () => {
  const features = featureData['AUTO SHOOT'].features;
  return (
    <section className="category-section">
      <h2>{featureData['AUTO SHOOT'].name}</h2>
      <ul className="feature-list">
        {features.map((f, i) => (
          <li key={i} className="feature-item">
            {f}
          </li>
        ))}
      </ul>
    </section>
  );
};

const Dribble = () => {
  const features = featureData['DRIBBLE'].features;
  return (
    <section className="category-section">
      <h2>{featureData['DRIBBLE'].name}</h2>
      <ul className="feature-list">
        {features.map((f, i) => (
          <li key={i} className="feature-item">
            {f}
          </li>
        ))}
      </ul>
    </section>
  );
};

const DribbleCombos = () => {
  const features = featureData['DRIBBLE COMBOS'].features;
  return (
    <section className="category-section">
      <h2>{featureData['DRIBBLE COMBOS'].name}</h2>
      <ul className="feature-list">
        {features.map((f, i) => (
          <li key={i} className="feature-item">
            {f}
          </li>
        ))}
      </ul>
    </section>
  );
};

const ComboCreator = () => {
  const features = featureData['COMBO CREATOR'].features;
  return (
    <section className="category-section">
      <h2>{featureData['COMBO CREATOR'].name}</h2>
      <ul className="feature-list">
        {features.map((f, i) => (
          <li key={i} className="feature-item">
            {f}
          </li>
        ))}
      </ul>
    </section>
  );
};

const MoveRecorder = () => {
  const features = featureData['MOVE RECORDER'].features;
  return (
    <section className="category-section">
      <h2>{featureData['MOVE RECORDER'].name}</h2>
      <ul className="feature-list">
        {features.map((f, i) => (
          <li key={i} className="feature-item">
            {f}
          </li>
        ))}
      </ul>
    </section>
  );
};

const BlockRebound = () => {
  const features = featureData['BLOCK AND REBOUND'].features;
  return (
    <section className="category-section">
      <h2>{featureData['BLOCK AND REBOUND'].name}</h2>
      <ul className="feature-list">
        {features.map((f, i) => (
          <li key={i} className="feature-item">
            {f}
          </li>
        ))}
      </ul>
    </section>
  );
};

const AutoGuard = () => {
  const features = featureData['AUTO GUARD'].features;
  return (
    <section className="category-section">
      <h2>{featureData['AUTO GUARD'].name}</h2>
      <ul className="feature-list">
        {features.map((f, i) => (
          <li key={i} className="feature-item">
            {f}
          </li>
        ))}
      </ul>
    </section>
  );
};

const PracticeDefender = () => {
  const features = featureData['PRACTICE DEFENDER'].features;
  return (
    <section className="category-section">
      <h2>{featureData['PRACTICE DEFENDER'].name}</h2>
      <ul className="feature-list">
        {features.map((f, i) => (
          <li key={i} className="feature-item">
            {f}
          </li>
        ))}
      </ul>
    </section>
  );
};

const Spots = () => {
  const features = featureData['SPOTS'].features;
  return (
    <section className="category-section">
      <h2>{featureData['SPOTS'].name}</h2>
      <ul className="feature-list">
        {features.map((f, i) => (
          <li key={i} className="feature-item">
            {f}
          </li>
        ))}
      </ul>
    </section>
  );
};

const PassLink = () => {
  const features = featureData['PASS LINK'].features;
  return (
    <section className="category-section">
      <h2>{featureData['PASS LINK'].name}</h2>
      <ul className="feature-list">
        {features.map((f, i) => (
          <li key={i} className="feature-item">
            {f}
          </li>
        ))}
      </ul>
    </section>
  );
};

const Player = () => {
  const features = featureData['PLAYER'].features;
  return (
    <section className="category-section">
      <h2>{featureData['PLAYER'].name}</h2>
      <ul className="feature-list">
        {features.map((f, i) => (
          <li key={i} className="feature-item">
            {f}
          </li>
        ))}
      </ul>
    </section>
  );
};

const World = () => {
  const features = featureData['WORLD'].features;
  return (
    <section className="category-section">
      <h2>{featureData['WORLD'].name}</h2>
      <ul className="feature-list">
        {features.map((f, i) => (
          <li key={i} className="feature-item">
            {f}
          </li>
        ))}
      </ul>
    </section>
  );
};

const IdentityCelebrations = () => {
  const features = featureData['IDENTITY AND CELEBRATIONS'].features;
  return (
    <section className="category-section">
      <h2>{featureData['IDENTITY AND CELEBRATIONS'].name}</h2>
      <ul className="feature-list">
        {features.map((f, i) => (
          <li key={i} className="feature-item">
            {f}
          </li>
        ))}
      </ul>
    </section>
  );
};

const CustGreenEffects = () => {
  const features = featureData['CUSTOM GREEN EFFECTS'].features;
  return (
    <section className="category-section">
      <h2>{featureData['CUSTOM GREEN EFFECTS'].name}</h2>
      <ul className="feature-list">
        {features.map((f, i) => (
          <li key={i} className="feature-item">
            {f}
          </li>
        ))}
      </ul>
      </section>
    );
  };
  
  const IdentityCelebrations = () => {
    const features = featureData['IDENTITY AND CELEBRATIONS'].features;
    return (
      <section className="category-section">
        <h2>{featureData['IDENTITY AND CELEBRATIONS'].name}</h2>
        <ul className="feature-list">
          {features.map((f, i) => (
            <li key={i} className="feature-item">
              {f}
            </li>
          ))}
        </ul>
      </section>
    );
  };
  
  const CustomMeter = () => {
    const features = featureData['CUSTOM METER'].features;
    return (
      <section className="category-section">
        <h2>{featureData['CUSTOM METER'].name}</h2>
        <ul className="feature-list">
          {features.map((f, i) => (
            <li key={i} className="feature-item">
              {f}
            </li>
          ))}
        </ul>
      </section>
    );
  };
  
  const HomeAndInfo = () => {
    const features = featureData['HOME AND INFO'].features;
    return (
      <section className="category-section">
        <h2>{featureData['HOME AND INFO'].name}</h2>
        <ul className="feature-list">
          {features.map((f, i) => (
            <li key={i} className="feature-item">
              {f}
            </li>
          ))}
        </ul>
      </section>
    );
  };
  
  const Settings = () => {
    const features = featureData['SETTINGS'].features;
    return (
      <section className="category-section">
        <h2>{featureData['SETTINGS'].name}</h2>
        <ul className="feature-list">
          {features.map((f, i) => (
            <li key={i} className="feature-item">
              {f}
            </li>
          ))}
        </ul>
      </section>
    );
  };
  
  const App = () => {
    return (
      <div className="app">
        <AutoPlay />
        <BadgeFarm />
        <Rec />
        <PerfectTiming />
        <AutoShoot />
        <Dribble />
        <DribbleCombos />
        <ComboCreator />
        <MoveRecorder />
        <BlockRebound />
        <AutoGuard />
        <PracticeDefender />
        <Spots />
        <PassLink />
        <Player />
        <World />
        <IdentityCelebrations />
        <CustGreenEffects />
        <CustomMeter />
        <HomeAndInfo />
        <Settings />
      </div>
    );
  };
  
  export default App;