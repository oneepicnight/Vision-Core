# Vision-Core v1.6-r4 Independent Review Limitations

1. This was a design and static-evidence review. No Core runtime, database,
   migration, filesystem adapter, durability primitive, or sled store was
   executed.
2. Capacity and durability conclusions establish that the written contract is
   fail-closed. A future implementation still requires platform/filesystem-
   specific adapter review and interruption testing on every supported target.
3. The source worktree's later status-only tip was inspected only to confirm it
   was not substituted. The review disposition binds exclusively to commit
   `bb54376cbe8846666ba6689e88816a85cfe03ee7`, tree
   `38bc9386d85bf169bfb64f8b6a2c069057c25fe8`.
4. The r4 supplied manifest covers 29 named inputs, not the complete docs tree.
   That limitation is material because the blocking authority conflict occurs
   in two omitted but navigable documents.
5. Prior census cryptographic evidence was not re-signed or altered. The
   committed closeout and retained verification results were checked as design
   inputs; no private key material was accessed.
6. Passing owner and preserved models are evidence of retained behavior, not a
   proof that their scan surfaces are complete. The fresh model deliberately
   expands the authority scan and exposes the omitted conflict.
