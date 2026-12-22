import { Nyu, NyuScene, type NyuPose, type NyuSceneName } from '@uwusuite/design';
import symbol from '../../../brand/uwupulse-symbol.svg';
import { useNyuLoaded } from './nyu';

// The installer's moments with the package's painted Nyu (main.tsx loads her
// poses). A build without them shows the app's symbol with a beating heart.

const SIZE = 'mx-auto h-40 w-auto max-w-full';

function Scene({
  pose,
  scene,
  motion,
}: {
  pose?: NyuPose;
  scene?: NyuSceneName;
  motion?: 'bob' | 'hop';
}) {
  if (!useNyuLoaded())
    return <img src={symbol} alt="" draggable={false} className={`${SIZE} setup-heartbeat`} />;
  if (scene) return <NyuScene name={scene} motion={motion} className={SIZE} />;
  return pose ? <Nyu pose={pose} motion={motion} className={SIZE} /> : null;
}

export const WelcomeScene = () => <Scene pose="winkt" />;
export const WorkingScene = () => <Scene pose="wartet" motion="bob" />;
export const DoneScene = () => <Scene scene="done" motion="hop" />;
export const PuzzledScene = () => <Scene scene="puzzled" />;
export const GoodbyeScene = () => <Scene scene="goodbye" />;
