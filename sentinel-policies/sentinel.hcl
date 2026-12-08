policy "tag-policy" {
  source            = "./tag-policy.sentinel"
  enforcement_level = "hard-mandatory"
}

policy "resource-policy" {
  source            = "./resource-policy.sentinel"
  enforcement_level = "hard-mandatory"
}

policy "region-policy" {
  source            = "./region-policy.sentinel"
  enforcement_level = "hard-mandatory"
}
