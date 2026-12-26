import type {ReactNode} from 'react';

export type Block =
  | {type: 'heading' | 'p'; text: string}
  | {type: 'list'; items: string[]};

/** Turns the email addresses in a paragraph into links. */
function withEmailLinks(text: string): ReactNode[] {
  return text
    .split(/([\w.]+@[\w-]+\.\w+)/)
    .map((part, i) => (i % 2 ? <a key={i} href={`mailto:${part}`}>{part}</a> : part));
}

export function Legal({title, blocks}: {title: string; blocks: Block[]}) {
  return (
    <article className="page legal wrap">
      <title>{`${title} | Living HOPE Services`}</title>
      <h1>{title}</h1>
      {blocks.map((block, i) => {
        if (block.type === 'list') return <ul key={i}>{block.items.map(item => <li key={item}>{item}</li>)}</ul>;
        if (block.type === 'heading') return <h2 key={i}>{block.text}</h2>;
        return <p key={i}>{withEmailLinks(block.text)}</p>;
      })}
    </article>
  );
}
