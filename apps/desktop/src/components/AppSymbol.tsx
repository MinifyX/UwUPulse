import symbol from '../../../../brand/uwupulse-symbol.svg';

/** UwUPulse's app symbol. Decorative: the name always stands next to it. */
export function AppSymbol({ size = 20 }: { size?: number }) {
  return <img src={symbol} alt="" width={size} height={size} draggable={false} />;
}
