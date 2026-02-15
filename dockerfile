FROM debian:bookworm-slim  
LABEL "language"="dns"  
LABEL "framework"="bind9"  
WORKDIR /etc/bind  
# Install BIND 9 with DoH support  
RUN apt-get update && apt-get install -y \  
    bind9 \  
    bind9-utils \  
    bind9-doc \  
    libnghttp2-14 \  
    ca-certificates \  
    && rm -rf /var/lib/apt/lists/*  
# Create named.conf with privacy-focused settings  
RUN cat > /etc/bind/named.conf.local << 'EOF'  
zone "." {  
    type hint;  
    file "/usr/share/dns/root.hints";  
};  
EOF  
# Create privacy-focused options configuration  
RUN cat > /etc/bind/named.conf.options << 'EOF'  
options {  
    directory "/var/cache/bind";  
      
    # Listen on all interfaces for DoH on port 8080  
    http {  
        endpoints { "/" ; };  
    };  
      
    # Privacy settings - no logging  
    querylog no;  
      
    # Disable query logging  
    logging {  
        category default { null; };  
        category queries { null; };  
        category query-errors { null; };  
    };  
      
    # Enable DNSSEC validation  
    dnssec-validation auto;  
      
    # Query name minimization for privacy  
    qname-minimization strict;  
      
    # Forward to public recursive resolvers  
    forwarders {  
        1.1.1.1;  
        1.0.0.1;  
        8.8.8.8;  
        8.8.4.4;  
    };  
      
    # Disable version queries  
    version none;  
      
    # Disable hostname queries  
    hostname none;  
      
    # Disable server-id queries  
    server-id none;  
      
    # Rate limiting  
    rate-limit {  
        responses-per-second 10;  
        window 5;  
    };  
};  
EOF  
# Fix permissions  
RUN chown -R bind:bind /etc/bind /var/cache/bind /var/lib/bind  
EXPOSE 8080  
# Run BIND in foreground  
CMD ["/usr/sbin/named", "-f", "-u", "bind", "-c", "/etc/bind/named.conf"]  
