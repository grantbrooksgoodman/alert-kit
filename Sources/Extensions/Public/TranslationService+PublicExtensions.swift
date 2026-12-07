//
//  TranslationService+PublicExtensions.swift
//
//  Created by Grant Brooks Goodman.
//  Copyright © NEOTechnica Corporation. All rights reserved.
//

/* Native */
import Foundation

/* Proprietary */
import Translator

@MainActor
extension TranslationService: AlertKit.TranslationDelegate {
    /// Translates the given inputs and returns the results,
    /// waiting no longer than the specified timeout.
    ///
    /// AlertKit calls this method when no translation delegate is
    /// registered. The method doesn't display a heads-up display.
    ///
    /// If the translation doesn't complete within the duration of
    /// `timeoutConfig`, the method stops waiting for it. The
    /// translation continues in the background, and its results
    /// are discarded.
    ///
    /// - Parameters:
    ///   - inputs: The translation inputs to translate.
    ///   - languagePair: The source and target languages for
    ///     the translation.
    ///   - hudConfig: The configuration for the translation
    ///     HUD. This method ignores the value.
    ///   - timeoutConfig: The configuration that controls
    ///     timeout behavior. The default is the value of
    ///     ``AlertKit/Config/translationTimeoutConfig``.
    ///
    /// - Returns: The completed translations. If the translation
    ///   times out and `returnsInputsOnFailure` is `true`, each
    ///   translation's output is its original untranslated
    ///   string.
    ///
    /// - Throws: An error if the translation operation fails, or
    ///   `TranslationError.timedOut` if the translation times
    ///   out and `returnsInputsOnFailure` is `false`.
    public func getTranslations(
        _ inputs: [TranslationInput],
        languagePair: LanguagePair,
        hud hudConfig: AlertKit.HUDConfig? = nil,
        timeout timeoutConfig: AlertKit.TranslationTimeoutConfig = AlertKit.config.translationTimeoutConfig
    ) async throws -> [Translation] {
        try await withCheckedContinuation { continuation in
            let continuation = ContinuationGuard<Result<[Translation], any Error>>(
                continuation,
                fallbackValue: .failure(TranslationError.timedOut)
            )

            let timeoutTask = Task {
                try await Task.sleep(for: timeoutConfig.duration)
                guard timeoutConfig.returnsInputsOnFailure else {
                    return continuation.resume(
                        returning: .failure(TranslationError.timedOut)
                    )
                }

                continuation.resume(
                    returning: .success(inputs.map {
                        .init(
                            input: $0,
                            output: $0.original.sanitized,
                            languagePair: languagePair
                        )
                    })
                )
            }

            Task {
                let result: Result<[Translation], any Error>

                do {
                    result = try await .success(getTranslations(
                        inputs,
                        languagePair: languagePair
                    ))
                } catch {
                    result = .failure(error)
                }

                timeoutTask.cancel()
                continuation.resume(returning: result)
            }
        }
        .get()
    }
}
