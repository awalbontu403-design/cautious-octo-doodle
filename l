git clone https://github.com/yourusername/react-fire-starter.git
cd react-fire-starter
npm install
npm run dev
src/
├── components/
│   ├── AvatarDisplay.tsx
│   ├── WardrobePanel.tsx
│   └── CameraOverlay.tsx
├── pages/
│   ├── Game.tsx
│   └── ... (Login, etc.)
├── recoil/
│   └── wardrobeAtom.ts
└── App.tsx  (add Game route)
import { atom } from 'recoil';

export type ClothingItem = {
  id: string;
  type: 'hat' | 'top' | 'bottom' | 'shoes';
  imgUrl: string;
};

export type Outfit = {
  hat?: ClothingItem;
  top?: ClothingItem;
  bottom?: ClothingItem;
  shoes?: ClothingItem;
};

export const wardrobeState = atom<ClothingItem[]>({
  key: 'wardrobeState',
  default: [
    // Predefined items (replace with your images)
    { id: 'hat1', type: 'hat', imgUrl: '/images/hat1.png' },
    // ...
  ],
});

export const outfitState = atom<Outfit>({
  key: 'outfitState',
  default: {},
});
import React from 'react';
import { useRecoilValue } from 'recoil';
import { outfitState } from '../recoil/wardrobeAtom';

const AvatarDisplay: React.FC = () => {
  const outfit = useRecoilValue(outfitState);

  return (
    <div className="avatar-display relative w-64 h-128">
      <img src="/images/base-avatar.png" alt="Avatar" className="absolute" />
      {outfit.hat && <img src={outfit.hat.imgUrl} alt="Hat" className="absolute hat" />}
      {outfit.top && <img src={outfit.top.imgUrl} alt="Top" className="absolute top" />}
      {outfit.bottom && <img src={outfit.bottom.imgUrl} alt="Bottom" className="absolute bottom" />}
      {outfit.shoes && <img src={outfit.shoes.imgUrl} alt="Shoes" className="absolute shoes" />}
    </div>
  );
};

export default AvatarDisplay;
import React from 'react';
import { useRecoilState, useRecoilValue } from 'recoil';
import { wardrobeState, outfitState, ClothingItem } from '../recoil/wardrobeAtom';

const WardrobePanel: React.FC = () => {
  const wardrobe = useRecoilValue(wardrobeState);
  const [outfit, setOutfit] = useRecoilState(outfitState);

  const onSelect = (item: ClothingItem) => {
    setOutfit(prev => ({ ...prev, [item.type]: item }));
  };

  return (
    <div className="wardrobe-panel grid grid-cols-2 gap-2">
      {wardrobe.map(item => (
        <img
          key={item.id}
          src={item.imgUrl}
          alt={item.id}
          className="w-16 h-16 cursor-pointer"
          onClick={() => onSelect(item)}
        />
      ))}
    </div>
  );
};

export default WardrobePanel;
import React, { useRef, useEffect, useState } from 'react';

const CameraOverlay: React.FC = () => {
  const videoRef = useRef<HTMLVideoElement>(null);
  const [streamError, setStreamError] = useState(false);

  useEffect(() => {
    navigator.mediaDevices
      .getUserMedia({ video: true })
      .then(stream => {
        if (videoRef.current) videoRef.current.srcObject = stream;
      })
      .catch(() => setStreamError(true));

    return () => {
      if (videoRef.current && videoRef.current.srcObject) {
        (videoRef.current.srcObject as MediaStream).getTracks().forEach(track => track.stop());
      }
    };
  }, []);

  if (streamError) return <div>Unable to access camera.</div>;

  return <video ref={videoRef} autoPlay muted playsInline />;
};

export default CameraOverlay;
import React from 'react';
import AvatarDisplay from '../components/AvatarDisplay';
import WardrobePanel from '../components/WardrobePanel';
import CameraOverlay from '../components/CameraOverlay';

const Game: React.FC = () => {
  return (
    <div className="flex flex-col items-center p-4">
      <h1 className="text-2xl mb-4">Dress to Impress</h1>
      <div className="flex space-x-4">
        <AvatarDisplay />
        <WardrobePanel />
      </div>
      <div className="mt-4 w-80 h-80 border">
        <CameraOverlay />
      </div>
    </div>
  );
};

export default Game;
// In App.tsx or similar routing file
import Game from './pages/Game';

const privateRoutes = [
  { path: '/game', Component: Game },
  // ... other private routes
];
