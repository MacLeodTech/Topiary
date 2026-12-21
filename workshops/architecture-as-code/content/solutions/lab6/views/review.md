# Security review: orders platform

## The whole system

{{block-architecture this}}

## Where traffic is inspected and identity is checked

The two highlighted nodes carry the security argument: the firewall everything must cross, and the identity provider the API trusts.

{{block-architecture this highlight-nodes="waf,idp" theme-colors='{"boundary":{"fill":"#e3f2fd","stroke":"#1976d2"},"node":{"fill":"#fff3e0","stroke":"#f57c00"},"iface":{"fill":"#f3e5f5","stroke":"#7b1fa2"},"highlight":{"fill":"#ffcdd2","stroke":"#c62828","strokeWidth":"3"}}'}}

## Placing an order

{{flow-sequence this flow-id="place-order"}}
