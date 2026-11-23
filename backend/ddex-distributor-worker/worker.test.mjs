import assert from 'node:assert/strict';
import test from 'node:test';
import {
  handleDdexDistributorRequest,
  resetDdexInMemoryCatalog,
} from './worker.mjs';

const SAMPLE_DDEX_NEW_RELEASE_XML = `<?xml version="1.0" encoding="UTF-8"?>
<ern:NewReleaseMessage xmlns:ern="http://ddex.net/xml/ern/43" MessageSchemaVersionId="ern/43">
  <MessageHeader>
    <MessageId>MSG_DISTROKID_2026_001</MessageId>
    <MessageSender>
      <PartyId>PADPIDA2013042401U</PartyId>
      <PartyName><FullName>DistroKid</FullName></PartyName>
    </MessageSender>
    <UpdateIndicator>OriginalMessage</UpdateIndicator>
  </MessageHeader>
  <ResourceList>
    <SoundRecording>
      <ResourceReference>A1</ResourceReference>
      <SoundRecordingId>
        <ISRC>ZMDND2600101</ISRC>
      </SoundRecordingId>
      <ReferenceTitle>
        <TitleText>Aweah (Lusaka VIP Mix)</TitleText>
      </ReferenceTitle>
      <DisplayArtist>
        <PartyName><FullName>Yo Maps</FullName></PartyName>
        <ArtistRole>MainArtist</ArtistRole>
      </DisplayArtist>
      <DisplayArtist>
        <PartyName><FullName>Chef 187</FullName></PartyName>
        <ArtistRole>FeaturedArtist</ArtistRole>
      </DisplayArtist>
      <Duration>PT3M45S</Duration>
      <ParentalWarningType>NotExplicit</ParentalWarningType>
      <TechnicalSoundRecordingDetails>
        <AudioCodecType>FLAC</AudioCodecType>
        <File><FileName>ZMDND2600101.flac</FileName></File>
      </TechnicalSoundRecordingDetails>
    </SoundRecording>
    <Image>
      <ResourceReference>IMG1</ResourceReference>
      <ImageType>FrontCoverImage</ImageType>
      <TechnicalImageDetails>
        <File><FileName>cover_600249812345.jpg</FileName></File>
      </TechnicalImageDetails>
    </Image>
  </ResourceList>
  <ReleaseList>
    <Release IsMainRelease="true">
      <ReleaseReference>R0</ReleaseReference>
      <ReleaseId>
        <ICPN>600249812345</ICPN>
      </ReleaseId>
      <ReleaseType>Single</ReleaseType>
      <DisplayTitleText>Aweah (Lusaka VIP Mix)</DisplayTitleText>
      <DisplayArtist>
        <PartyName><FullName>Yo Maps</FullName></PartyName>
        <ArtistRole>MainArtist</ArtistRole>
      </DisplayArtist>
      <DisplayArtist>
        <PartyName><FullName>Chef 187</FullName></PartyName>
        <ArtistRole>FeaturedArtist</ArtistRole>
      </DisplayArtist>
      <LabelName>Olios Records</LabelName>
      <Genre>
        <GenreText>Afrobeats</GenreText>
        <SubGenre>Zed Beats</SubGenre>
      </Genre>
      <ReleaseDate>2026-11-20</ReleaseDate>
    </Release>
  </ReleaseList>
  <DealList>
    <ReleaseDeal>
      <DealReleaseReference>R0</DealReleaseReference>
      <Deal>
        <DealTerms>
          <CommercialModelType>SubscriptionModel</CommercialModelType>
          <Usage>
            <UseType>OnDemandStream</UseType>
            <UseType>ConditionalDownload</UseType>
          </Usage>
          <TerritoryCode>ZM</TerritoryCode>
          <ValidityPeriod>
            <StartDate>2026-11-20</StartDate>
          </ValidityPeriod>
        </DealTerms>
      </Deal>
    </ReleaseDeal>
  </DealList>
</ern:NewReleaseMessage>`;

test('Dedicated DDEX Distributor Worker lists universal distributors and health status', async () => {
  const healthRes = await handleDdexDistributorRequest(
    new Request('https://ddex.workers.dev/ddex/health'),
  );
  assert.equal(healthRes.status, 200);
  const health = await healthRes.json();
  assert.equal(health.service, 'dunda-ddex-distributor');
  assert.ok(health.supportedDistributorsCount >= 12);

  const distRes = await handleDdexDistributorRequest(
    new Request('https://ddex.workers.dev/ddex/distributors'),
  );
  assert.equal(distRes.status, 200);
  const distJson = await distRes.json();
  assert.equal(distJson.openIngestion, true);
  assert.ok(distJson.distributors.some((d) => d.name === 'DistroKid'));
  assert.ok(distJson.distributors.some((d) => d.name === 'Believe Digital'));
});

test('Dedicated DDEX Distributor Worker ingests NewReleaseMessage, MetadataUpdate, and PurgeReleaseMessage takedown', async () => {
  resetDdexInMemoryCatalog();

  const ingestRes = await handleDdexDistributorRequest(
    new Request('https://ddex.workers.dev/ddex/ingest', {
      method: 'POST',
      headers: { 'Content-Type': 'application/xml' },
      body: SAMPLE_DDEX_NEW_RELEASE_XML,
    }),
  );
  assert.equal(ingestRes.status, 201);
  const body = await ingestRes.json();

  assert.equal(body.ok, true);
  assert.equal(body.worker, 'dunda-ddex-distributor');
  assert.equal(body.distributor.name, 'DistroKid');
  assert.equal(body.distributor.dpid, 'PADPIDA2013042401U');
  assert.equal(body.actionType, 'NEW_RELEASE');
  assert.equal(body.parsed.release.upc, '600249812345');
  assert.equal(body.parsed.tracks[0].isrc, 'ZMDND2600101');
  assert.equal(body.parsed.dealTerms.onDemandStream, true);
  assert.equal(body.parsed.dealTerms.conditionalDownload, true);

  // Update metadata
  const updateXml = SAMPLE_DDEX_NEW_RELEASE_XML
    .replace('OriginalMessage', 'UpdateMessage')
    .replace('<GenreText>Afrobeats</GenreText>', '<GenreText>Amapiano Soul</GenreText>')
    .replace('<TerritoryCode>ZM</TerritoryCode>', '<TerritoryCode>Worldwide</TerritoryCode>');

  const updateRes = await handleDdexDistributorRequest(
    new Request('https://ddex.workers.dev/ddex/ingest', {
      method: 'POST',
      headers: { 'Content-Type': 'application/xml' },
      body: updateXml,
    }),
  );
  assert.equal(updateRes.status, 200);
  const updateBody = await updateRes.json();
  assert.equal(updateBody.actionType, 'METADATA_UPDATE');
  assert.equal(updateBody.database.operation, 'UPDATED');
  assert.equal(updateBody.database.release.genre, 'Amapiano Soul');

  // PurgeReleaseMessage takedown
  const purgeXml = `<?xml version="1.0" encoding="UTF-8"?>
  <ern:PurgeReleaseMessage xmlns:ern="http://ddex.net/xml/ern/43">
    <MessageHeader><MessageId>MSG_PURGE_001</MessageId></MessageHeader>
    <PurgedRelease>
      <ReleaseId><ICPN>600249812345</ICPN></ReleaseId>
      <ResourceId><ISRC>ZMDND2600101</ISRC></ResourceId>
    </PurgedRelease>
  </ern:PurgeReleaseMessage>`;

  const purgeRes = await handleDdexDistributorRequest(
    new Request('https://ddex.workers.dev/ddex/ingest', {
      method: 'POST',
      headers: { 'Content-Type': 'application/xml' },
      body: purgeXml,
    }),
  );
  assert.equal(purgeRes.status, 200);
  const purgeBody = await purgeRes.json();
  assert.equal(purgeBody.actionType, 'TAKEDOWN');
  assert.equal(purgeBody.database.status, 'PURGED');
});
