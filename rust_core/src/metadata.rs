use crate::models::LinkMetadata;

pub fn normalize_url(raw: &str) -> Result<(String, String), String> {
    let trimmed = raw.trim();
    if trimmed.is_empty() {
        return Err("URL tidak boleh kosong".to_string());
    }

    let with_scheme = if trimmed.starts_with("http://") || trimmed.starts_with("https://") {
        trimmed.to_string()
    } else if trimmed.contains("://") {
        return Err("Gunakan tautan http atau https".to_string());
    } else {
        format!("https://{}", trimmed)
    };

    let without_scheme = with_scheme
        .strip_prefix("https://")
        .or_else(|| with_scheme.strip_prefix("http://"))
        .unwrap_or(&with_scheme);

    let host_port = without_scheme
        .split(['/', '?', '#'])
        .next()
        .unwrap_or("")
        .trim();

    if host_port.is_empty() || !host_port.contains('.') || host_port.contains(' ') {
        return Err("Format tautan tidak valid".to_string());
    }

    let host = host_port.split(':').next().unwrap_or(host_port);
    let clean_domain = host.strip_prefix("www.").unwrap_or(host).to_lowercase();

    Ok((with_scheme, clean_domain))
}

pub fn canonical_url_key(raw: &str) -> String {
    let trimmed = raw.trim();
    let without_scheme = trimmed
        .strip_prefix("https://")
        .or_else(|| trimmed.strip_prefix("http://"))
        .unwrap_or(trimmed);
    let without_www = without_scheme.strip_prefix("www.").unwrap_or(without_scheme);
    let (main_part, fragment) = match without_www.split_once('#') {
        Some((m, f)) => (m, Some(f)),
        None => (without_www, None),
    };
    let (path_part, query) = match main_part.split_once('?') {
        Some((p, q)) => (p, Some(q)),
        None => (main_part, None),
    };
    let (host, rest) = match path_part.split_once('/') {
        Some((h, r)) => (h.to_lowercase(), format!("/{}", r)),
        None => (path_part.to_lowercase(), String::new()),
    };
    let clean_rest = rest.trim_end_matches('/');
    let mut out = format!("{}{}", host, clean_rest);
    if let Some(q) = query {
        out.push('?');
        out.push_str(q);
    }
    if let Some(f) = fragment {
        if !f.is_empty() {
            out.push('#');
            out.push_str(f);
        }
    }
    out
}

pub fn decode_html_entities(input: &str) -> String {
    let mut out = String::with_capacity(input.len());
    let bytes = input.as_bytes();
    let mut i = 0;

    while i < bytes.len() {
        if bytes[i] == b'&' {
            if let Some(semi) = input[i..].find(';') {
                if semi > 1 && semi <= 10 {
                    let entity = &input[i + 1..i + semi];
                    let decoded = match entity {
                        "amp" => Some('&'),
                        "lt" => Some('<'),
                        "gt" => Some('>'),
                        "quot" => Some('"'),
                        "apos" => Some('\''),
                        "#39" => Some('\''),
                        "nbsp" => Some(' '),
                        _ if entity.starts_with('#') => {
                            let code = if entity.starts_with("#x") || entity.starts_with("#X") {
                                u32::from_str_radix(&entity[2..], 16).ok()
                            } else {
                                entity[1..].parse::<u32>().ok()
                            };
                            code.and_then(char::from_u32)
                        }
                        _ => None,
                    };
                    if let Some(ch) = decoded {
                        out.push(ch);
                        i += semi + 1;
                        continue;
                    }
                }
            }
        }
        if let Some(ch) = input[i..].chars().next() {
            out.push(ch);
            i += ch.len_utf8();
        } else {
            break;
        }
    }

    out
}

pub fn extract_html_metadata(html: &str, url: &str) -> LinkMetadata {
    let (normalized, domain) = normalize_url(url).unwrap_or_else(|_| (url.to_string(), String::new()));
    let lower = html.to_lowercase();

    let og_title = find_meta_content(html, &lower, &["og:title", "twitter:title"]);
    let page_title = find_tag_text(html, &lower, "title");
    let title = og_title
        .or(page_title)
        .map(|s| collapse_whitespace(&decode_html_entities(&s)))
        .filter(|s| !s.is_empty())
        .unwrap_or_else(|| domain.clone());

    let description = find_meta_content(
        html,
        &lower,
        &["og:description", "description", "twitter:description"],
    )
    .map(|s| collapse_whitespace(&decode_html_entities(&s)))
    .unwrap_or_default();

    let raw_image = find_meta_content(html, &lower, &["og:image", "twitter:image", "twitter:image:src"])
        .or_else(|| find_icon_href(html, &lower));

    let image_url = raw_image
        .map(|img| resolve_relative_url(&normalized, &decode_html_entities(&img)))
        .unwrap_or_default();

    LinkMetadata {
        url: normalized,
        domain,
        title,
        description,
        image_url,
    }
}

fn collapse_whitespace(input: &str) -> String {
    input.split_whitespace().collect::<Vec<_>>().join(" ")
}

fn find_tag_text(html: &str, lower: &str, tag: &str) -> Option<String> {
    let open = format!("<{}", tag);
    let close = format!("</{}>", tag);
    let start_idx = lower.find(&open)?;
    let gt_rel = lower[start_idx..].find('>')?;
    let content_start = start_idx + gt_rel + 1;
    let end_rel = lower[content_start..].find(&close)?;
    Some(html[content_start..content_start + end_rel].trim().to_string())
}

fn find_meta_content(html: &str, lower: &str, keys: &[&str]) -> Option<String> {
    let mut pos = 0;
    let mut tags = Vec::new();
    while let Some(rel) = lower[pos..].find("<meta") {
        let start = pos + rel;
        if let Some(end_rel) = lower[start..].find('>') {
            let end = start + end_rel + 1;
            tags.push((&html[start..end], &lower[start..end]));
            pos = end;
        } else {
            break;
        }
    }

    for key in keys {
        for (orig_tag, low_tag) in &tags {
            let prop_val = extract_attr(orig_tag, low_tag, "property")
                .or_else(|| extract_attr(orig_tag, low_tag, "name"));
            if let Some(val) = prop_val {
                if val.eq_ignore_ascii_case(key) {
                    if let Some(content) = extract_attr(orig_tag, low_tag, "content") {
                        let trimmed = content.trim();
                        if !trimmed.is_empty() {
                            return Some(trimmed.to_string());
                        }
                    }
                }
            }
        }
    }
    None
}

fn find_icon_href(html: &str, lower: &str) -> Option<String> {
    let mut pos = 0;
    while let Some(rel) = lower[pos..].find("<link") {
        let start = pos + rel;
        if let Some(end_rel) = lower[start..].find('>') {
            let end = start + end_rel + 1;
            let orig_tag = &html[start..end];
            let low_tag = &lower[start..end];
            if let Some(rel_attr) = extract_attr(orig_tag, low_tag, "rel") {
                let rel_l = rel_attr.to_lowercase();
                if rel_l.contains("apple-touch-icon") || rel_l == "icon" || rel_l == "shortcut icon" {
                    if let Some(href) = extract_attr(orig_tag, low_tag, "href") {
                        if !href.trim().is_empty() {
                            return Some(href.trim().to_string());
                        }
                    }
                }
            }
            pos = end;
        } else {
            break;
        }
    }
    None
}

fn extract_attr(orig_tag: &str, low_tag: &str, attr_name: &str) -> Option<String> {
    let mut search_from = 0;
    while let Some(rel) = low_tag[search_from..].find(attr_name) {
        let idx = search_from + rel;
        let prev_ok = idx == 0
            || matches!(
                low_tag.as_bytes()[idx - 1],
                b' ' | b'\t' | b'\n' | b'\r'
            );
        let after_idx = idx + attr_name.len();
        if prev_ok && after_idx < low_tag.len() {
            let rest_low = low_tag[after_idx..].trim_start();
            let offset = low_tag.len() - rest_low.len();
            if rest_low.starts_with('=') {
                let after_eq = orig_tag[offset + 1..].trim_start();
                if let Some(first) = after_eq.chars().next() {
                    if first == '"' || first == '\'' {
                        let inner = &after_eq[1..];
                        if let Some(end_q) = inner.find(first) {
                            return Some(inner[..end_q].to_string());
                        }
                    } else {
                        let end = after_eq
                            .find(|c: char| c.is_whitespace() || c == '>')
                            .unwrap_or(after_eq.len());
                        return Some(after_eq[..end].to_string());
                    }
                }
            }
        }
        search_from = after_idx;
    }
    None
}

fn resolve_relative_url(base_url: &str, target: &str) -> String {
    let t = target.trim();
    if t.starts_with("http://") || t.starts_with("https://") {
        return t.to_string();
    }
    let scheme = if base_url.starts_with("http://") {
        "http:"
    } else {
        "https:"
    };
    if t.starts_with("//") {
        return format!("{}{}", scheme, t);
    }
    let origin = if let Some(after_scheme) = base_url
        .strip_prefix("https://")
        .or_else(|| base_url.strip_prefix("http://"))
    {
        let host = after_scheme.split('/').next().unwrap_or("");
        format!("{}//{}", scheme, host)
    } else {
        return t.to_string();
    };
    if t.starts_with('/') {
        format!("{}{}", origin, t)
    } else {
        format!("{}/{}", origin, t)
    }
}
