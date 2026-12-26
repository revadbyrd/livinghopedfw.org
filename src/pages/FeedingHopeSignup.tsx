import {useRef, useState} from 'react';
import {Link} from 'react-router';
import {Banner} from '@astryxdesign/core/Banner';
import {FeedingHopeForm} from '../FeedingHopeForm';
import {PageHead} from '../PageHead';
import {isPreview, submitFeedingHope, type Submission} from '../submissions';

export default function FeedingHopeSignup() {
  const [sent, setSent] = useState(false);
  const trap = useRef<HTMLInputElement>(null);

  async function save(submission: Submission) {
    // Only a bot fills in the hidden field. It sees a thank-you, and nothing is saved.
    if (!trap.current?.value) await submitFeedingHope(submission);
    setSent(true);
    window.scrollTo(0, 0);
  }

  if (sent) {
    return (
      <div role="status">
        <title>Form received | Living HOPE Services</title>
        <PageHead title="We have your form" tone="gold">
          <p>
            We will contact you to schedule a qualifying interview. Completing this form does not automatically make
            you a client. If approved, you will be notified.
          </p>
        </PageHead>
      </div>
    );
  }

  return (
    <>
      <title>Feeding Hope client prospect form | Living HOPE Services</title>
      <PageHead title="Feeding Hope client prospect form" tone="gold">
        <p>
          Feeding Hope is a client-based program. Completing this form does not automatically make you a client. It
          provides us with a means to contact you to schedule a qualifying interview. If approved, you will be notified.
        </p>
      </PageHead>
      <div className="page wrap">
        {isPreview && (
          <Banner
            status="warning"
            title="This form is not taking requests yet"
            description="The new site is a preview. Nothing you type here is sent or saved."
          />
        )}
        <FeedingHopeForm submitLabel="Submit" isDisabled={isPreview} onSave={save}>
          <div className="trap" aria-hidden="true">
            <label htmlFor="website">Leave this field empty</label>
            <input ref={trap} id="website" name="website" tabIndex={-1} autoComplete="off" />
          </div>
          <p>
            We use your answers to contact you about Feeding Hope. Read our <Link to="/privacy">Privacy Statement</Link>.
          </p>
        </FeedingHopeForm>
      </div>
    </>
  );
}
