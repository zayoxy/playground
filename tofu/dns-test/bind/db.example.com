$TTL 3600
$ORIGIN example.com.
@ IN SOA ns.example.com. admin.example.com. (
    1      ; serial
    3600   ; refresh
    600    ; retry
    604800 ; expire
    300    ; negative cache TTL
)
@  IN NS ns.example.com.
ns IN A  127.0.0.1
