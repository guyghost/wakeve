import { defineEnvVars } from '@sveltejs/kit/env'

const optionalString = (value: string | undefined) => value

// Validate the identifiers when serving AASA so missing configuration returns
// HTTP 503 without preventing the public legal pages from starting.
export const variables = defineEnvVars({
  APPLE_TEAM_ID: { schema: optionalString },
  TEAM_ID: { schema: optionalString },
  IOS_BUNDLE_ID: { schema: optionalString }
})
