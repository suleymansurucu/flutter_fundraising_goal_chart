import { readFileSync } from 'node:fs';
import { after, before, beforeEach, test } from 'node:test';
import { assertFails, assertSucceeds, initializeTestEnvironment } from '@firebase/rules-unit-testing';
import { collection, collectionGroup, deleteDoc, doc, getDoc, getDocs, setDoc, Timestamp } from 'firebase/firestore';

let env, owner, other, visitor;
const campaign = { userID: 'owner', fundraisingID: 'c1', uniqueName: 'Roof', communities: [] };
const donation = { userID: 'owner', fundraisingID: 'c1', communityName: 'Roof', donorName: 'Ada', donationAmount: 5, timestamp: Timestamp.now() };
const chart = { ownerID: 'owner', title: 'Roof', slogan: '', communities: [], recent: [] };
const campaignPath = 'users/owner/fundraiser/c1';

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-charity',
    firestore: { rules: readFileSync('../firestore.rules', 'utf8') },
  });
  owner = env.authenticatedContext('owner').firestore();
  other = env.authenticatedContext('other').firestore();
  visitor = env.unauthenticatedContext().firestore();
});
after(() => env.cleanup());
beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();
    await setDoc(doc(db, 'users/owner'), { userID: 'owner', email: 'a@example.com' });
    await setDoc(doc(db, campaignPath), campaign);
    await setDoc(doc(db, `${campaignPath}/donations/d1`), donation);
    await setDoc(doc(db, 'publicCharts/c1'), chart);
  });
});

test('profiles, campaigns and donations are closed to everyone else', async () => {
  for (const db of [other, visitor]) {
    await assertFails(getDocs(collection(db, 'users')));
    await assertFails(getDocs(collectionGroup(db, 'donations')));
    for (const path of ['users/owner', campaignPath, `${campaignPath}/donations/d1`]) {
      await assertFails(getDoc(doc(db, path)));
      await assertFails(deleteDoc(doc(db, path)));
    }
    await assertFails(setDoc(doc(db, `${campaignPath}/donations/d2`), donation));
    await assertFails(setDoc(doc(db, 'users/owner'), { userID: 'owner' }));
  }
});

test('owners manage their own data', async () => {
  await assertSucceeds(getDoc(doc(owner, 'users/owner')));
  await assertSucceeds(setDoc(doc(owner, campaignPath), { ...campaign, uniqueName: 'New' }));
  await assertSucceeds(getDocs(collection(owner, `${campaignPath}/donations`)));
  await assertSucceeds(setDoc(doc(owner, `${campaignPath}/donations/d2`), donation));
  await assertSucceeds(deleteDoc(doc(owner, `${campaignPath}/donations/d1`)));
});

test('invalid donations are refused', async () => {
  for (const bad of [{ donationAmount: '5' }, { donationAmount: -1 }, { donorName: 'x'.repeat(201) }, { userID: 'other' }]) {
    await assertFails(setDoc(doc(owner, `${campaignPath}/donations/d2`), { ...donation, ...bad }));
  }
});

test('a shared chart opens by link but cannot be listed or changed', async () => {
  await assertSucceeds(getDoc(doc(visitor, 'publicCharts/c1')));
  await assertFails(getDocs(collection(visitor, 'publicCharts')));
  await assertFails(setDoc(doc(other, 'publicCharts/c1'), { ...chart, ownerID: 'other' }));
  await assertFails(deleteDoc(doc(other, 'publicCharts/c1')));
  await assertSucceeds(setDoc(doc(owner, 'publicCharts/c1'), { ...chart, title: 'New' }));
  await assertSucceeds(deleteDoc(doc(owner, 'publicCharts/c1')));
});

test('a chart can only be published for a campaign you own', async () => {
  await assertFails(setDoc(doc(other, 'publicCharts/c2'), { ...chart, ownerID: 'other' }));
});

test('unknown collections are closed', async () => {
  await assertFails(getDoc(doc(owner, 'anything/else')));
});
