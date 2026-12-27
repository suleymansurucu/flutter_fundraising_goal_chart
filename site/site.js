// Links from the previous version looked like /#/sing-in.
if (/^#\/[A-Za-z0-9]/.test(location.hash)) location.replace(location.hash.slice(1));

// The demo on the home page. Nothing is sent or stored.
const goal = 10000;
let raised = 6400;
let next = 0;
const samples = [['E*** D***', 150], ['Anonymous', 400], ['J*** W***', 75], ['F*** Y***', 1000], ['O*** B***', 250]];
document.getElementById('donate').addEventListener('click', () => {
  if (raised >= goal) raised = 6400;
  const [name, amount] = samples[next++ % samples.length];
  raised = Math.min(raised + amount, goal);
  const height = 237 * raised / goal;
  const fill = document.getElementById('fill');
  fill.style.y = `${250 - height}px`;
  fill.style.height = `${height}px`;
  document.getElementById('total').textContent = `$${raised.toLocaleString('en-US')}`;
  document.getElementById('percent').textContent = `${Math.floor(raised / goal * 100)}%`;
  const item = document.createElement('li');
  const donor = document.createElement('span');
  const gift = document.createElement('b');
  donor.textContent = name;
  gift.textContent = `$${amount.toLocaleString('en-US')}`;
  item.append(donor, gift);
  const list = document.getElementById('donors');
  list.prepend(item);
  while (list.children.length > 3) list.lastChild.remove();
});
