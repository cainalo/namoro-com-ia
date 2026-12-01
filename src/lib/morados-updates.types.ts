export type GitHubReleaseAsset = {
  name: string;
  browser_download_url: string;
  digest?: string | null;
};