use crate::models::LinkMetadata;

fn strip_http_scheme_ci(input: &str) -> Option<(&'static str, &str)> {
    let bytes = input.as_bytes();
    if bytes.len() >= 8 && bytes[..8].eq_ignore_ascii_case(b"https://") {
        Some(("https://", &input[8..]))
    } else if bytes.len() >= 7 && bytes[..7].eq_ignore_ascii_case(b"http://") {
        Some(("http://", &input[7..]))
    } else {
        None
    }
}

fn is_valid_port(port: &str) -> bool {
    !port.is_empty()
        && port.bytes().all(|b| b.is_ascii_digit())
        && port.parse::<u16>().map(|p| p > 0).unwrap_or(false)
}

fn is_valid_host(host: &str) -> bool {
    if host.is_empty() || !host.contains('.') || host.starts_with('.') || host.ends_with('.') {
        return false;
    }
    if host.contains("..") {
        return false;
    }
    let labels: Vec<&str> = host.split('.').collect();
    if labels.len() < 2 {
        return false;
    }
    for label in &labels {
        if label.is_empty()
            || label.starts_with('-')
            || label.ends_with('-')
            || !label
                .chars()
                .all(|c| c.is_alphanumeric() || c == '-' || c == '_')
        {
            return false;
        }
    }
    if labels.iter().all(|l| l.bytes().all(|b| b.is_ascii_digit())) {
        return labels.len() == 4 && labels.iter().all(|l| l.parse::<u8>().is_ok());
    }
    let tld = labels.last().copied().unwrap_or("");
    tld.len() >= 2 && tld.chars().any(|c| c.is_alphabetic())
}

pub fn normalize_url(raw: &str) -> Result<(String, String), String> {
    let trimmed = raw.trim();
    if trimmed.is_empty() {
        return Err("URL tidak boleh kosong".to_string());
    }
    if trimmed.chars().any(|c| c.is_whitespace()) {
        return Err("Format tautan tidak valid".to_string());
    }

    let (scheme, after_scheme) = if let Some((s, rest)) = strip_http_scheme_ci(trimmed) {
        (s, rest)
    } else if let Some(pos) = trimmed.find("://") {
        let before = &trimmed[..pos];
        if !before.contains('/') && !before.contains('?') && !before.contains('#') {
            return Err("Gunakan tautan http atau https".to_string());
        }
        ("https://", trimmed)
    } else {
        let first_seg = trimmed.split(['/', '?', '#']).next().unwrap_or("");
        if let Some((_, after_colon)) = first_seg.split_once(':') {
            if !is_valid_port(after_colon) {
                return Err("Format tautan tidak valid".to_string());
            }
        }
        ("https://", trimmed)
    };

    let host_port = after_scheme
        .split(['/', '?', '#'])
        .next()
        .unwrap_or("")
        .trim();

    if host_port.is_empty() || host_port.contains('@') {
        return Err("Format tautan tidak valid".to_string());
    }

    let (host, port_suffix) = match host_port.split_once(':') {
        Some((h, port_str)) => {
            if !is_valid_port(port_str) {
                return Err("Format tautan tidak valid".to_string());
            }
            (h, format!(":{}", port_str))
        }
        None => (host_port, String::new()),
    };

    if !is_valid_host(host) {
        return Err("Format tautan tidak valid".to_string());
    }

    let host_lower = host.to_lowercase();
    let clean_domain = host_lower
        .strip_prefix("www.")
        .unwrap_or(&host_lower)
        .to_string();
    let rest = &after_scheme[host_port.len()..];
    let normalized_url = format!("{}{}{}{}", scheme, host_lower, port_suffix, rest);

    Ok((normalized_url, clean_domain))
}

pub fn canonical_url_key(raw: &str) -> String {
    let trimmed = raw.trim();
    let without_scheme = match strip_http_scheme_ci(trimmed) {
        Some((_, rest)) => rest,
        None => trimmed,
    };
    let (main_part, fragment) = match without_scheme.split_once('#') {
        Some((m, f)) => (m, Some(f)),
        None => (without_scheme, None),
    };
    let (path_part, query) = match main_part.split_once('?') {
        Some((p, q)) => (p, Some(q)),
        None => (main_part, None),
    };
    let (host_raw, rest) = match path_part.split_once('/') {
        Some((h, r)) => (h, format!("/{}", r)),
        None => (path_part, String::new()),
    };
    let host_lower = host_raw.to_lowercase();
    let host = host_lower.strip_prefix("www.").unwrap_or(&host_lower);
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
    let lower = html.to_ascii_lowercase();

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
    if strip_http_scheme_ci(t).is_some() {
        return t.to_string();
    }
    let scheme = match strip_http_scheme_ci(base_url) {
        Some(("http://", _)) => "http:",
        _ => "https:",
    };
    if t.starts_with("//") {
        return format!("{}{}", scheme, t);
    }
    let origin = if let Some((_, after_scheme)) = strip_http_scheme_ci(base_url) {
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
