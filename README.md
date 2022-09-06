<h1 align=center>EᗰᗷOᗩᖇᗪ</h1>

<br/>

> Emboard is a leadarboard management bot for discord with some additional general use features 
<br/>

Visit [website](https://emboard.evolvedmesh.com)

<br/>

## HTTP API
### **GET** `/emboard/status`

Returns status data of all shards:

```ts
[
  {
    shard: Number,
    isConnected: Boolean,
    latency: Number
    guilds: Array<String>
  }
]
```

<br/>

### **GET** `/emboard/get_guild/:guildId`

Returns a custom guild object:

```ts
{
  id: String,
  name: String,
  icon: String, // 256 pixel image url
  premiumSubscriptionCount: Number, // amount of boosts
  textChannels: [
    {
      id: String,
      name: String
    }
  ],
  voiceChannels: [
    {
      id: String,
      name: String
    }
  ],
  roles: [
    {
      id: String,
      name: String
    }
  ],
}
```
<br/>

### **POST** `/emboard/send_embed`

Send post request with body:
```ts
{
  guildId: String,
  channelId: String,
  payload: {
    title: String | null,
    url: String | null,
    description: String | null,
    color: String | null,
    thumbnail: {
      url: String | null
    },
    image: {
      url: String | null
    },
    fields: [
      {
        name: String,
        value: String,
        inline: Boolean
      }
    ]
  }
}
```
Returns status `200`

<br/>

### **PATCH** `/emboard/add_points`

Send patch request with body:
```ts
{
  authorId: String,
  stagedIds: Array<String>,
  guildId: String,
  pointsToAdd: String // Integer in string form
}
```
Returns status `200`

<br/>

### **PATCH** `/emboard/clean_leaderboard`

Send patch request with body:
```ts
{
  guildId: String
}
```
Returns status `200`